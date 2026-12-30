/* Flowbin store (Unlicense / CC0): the whole workspace (pages, databases, files, workflows, chats) lives in one object saved in this browser.
   Everything the person does AND everything the AI does goes through these same functions, so they can never disagree. */
(function (root) {
    'use strict';
    let KEY = 'flowbin_workspace_v1';
    const FB = root.Flowbin = root.Flowbin || {};
    const uid = (p) => p + Math.random().toString(36).slice(2, 8) + Date.now().toString(36).slice(-3);
    const now = () => Date.now();
    const clone = (o) => JSON.parse(JSON.stringify(o));
    let ws = null, saveT = 0, snap = null;
    const subs = new Set();
    const emit = (kind, info) => { subs.forEach((f) => { try { f(kind, info); } catch (e) { console.error(e); } }); };

    const PROP_TYPES = ['title', 'text', 'number', 'select', 'multi', 'status', 'date', 'checkbox', 'url', 'email', 'formula', 'relation', 'rollup'];
    const STATUS_DEFAULT = [{ name: 'To do', color: 'gray' }, { name: 'Doing', color: 'blue' }, { name: 'Done', color: 'green' }];
    const COLORS = ['gray', 'blue', 'green', 'orange', 'red', 'purple', 'pink', 'yellow'];

    function blank() { return { v: 1, pages: {}, files: {}, workflows: {}, comments: {}, messages: {}, shapes: {}, chats: [], settings: {}, created: now() }; }
    function load() {
        try { ws = JSON.parse(localStorage.getItem(KEY) || 'null'); } catch (e) { ws = null; }
        if (!ws || !ws.pages) { ws = blank(); if (FB.seed) FB.seed(); flush(); }
        ws.files = ws.files || {}; ws.workflows = ws.workflows || {}; ws.comments = ws.comments || {}; ws.messages = ws.messages || {}; ws.shapes = ws.shapes || {}; ws.chats = ws.chats || []; ws.settings = ws.settings || {};
        return ws;
    }
    function flush() {
        clearTimeout(saveT); if (FB.suppressSave || !ws) return;   // a page closed before the workspace loaded must not write an empty one over the saved copy
        try { localStorage.setItem(KEY, JSON.stringify(ws)); try { navigator.storage && navigator.storage.persist && navigator.storage.persist(); } catch (e) { /* fine */ } }
        catch (e) { emit('quota', e); }
    }
    const save = () => { clearTimeout(saveT); saveT = setTimeout(flush, 250); };
    const changed = (kind, info) => { save(); if (FB.cloud && FB.cloud.dirty) FB.cloud.dirty(); emit(kind || 'change', info); };
    if (root.addEventListener) { root.addEventListener('pagehide', () => { try { flush(); } catch (e) { /* fine */ } }); root.addEventListener('beforeunload', () => { try { flush(); } catch (e) { /* fine */ } }); }

    // ---------- dates ----------
    const pad = (n) => String(n).padStart(2, '0');
    const iso = (d) => d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
    const today = () => iso(new Date());
    // "today", "tomorrow", "+3d", "next week", "2026-12-25", "Dec 25" -> yyyy-mm-dd (or '' when it is not a date)
    function parseDate(v) {
        if (v == null || v === '') return '';
        if (v instanceof Date) return iso(v);
        const s = String(v).trim().toLowerCase();
        if (/^\d{4}-\d{2}-\d{2}/.test(s)) return s.slice(0, 10);
        const d = new Date(); d.setHours(12, 0, 0, 0);
        if (s === 'today' || s === 'now') return iso(d);
        if (s === 'tomorrow') { d.setDate(d.getDate() + 1); return iso(d); }
        if (s === 'yesterday') { d.setDate(d.getDate() - 1); return iso(d); }
        let m = /^([+-]\d+)\s*(d|w|m)?/.exec(s);
        if (m) { const n = parseInt(m[1], 10); if (m[2] === 'w') d.setDate(d.getDate() + n * 7); else if (m[2] === 'm') d.setMonth(d.getMonth() + n); else d.setDate(d.getDate() + n); return iso(d); }
        if (s === 'next week') { d.setDate(d.getDate() + 7); return iso(d); }
        if (s === 'next month') { d.setMonth(d.getMonth() + 1); return iso(d); }
        const days = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];
        m = /^(next\s+)?(sun|mon|tues?|wed(?:nes)?|thu(?:rs)?|fri|sat(?:ur)?)\w*$/.exec(s);
        if (m) { const t = days.findIndex((x) => x.startsWith(m[2].slice(0, 3))); let add = (t - d.getDay() + 7) % 7; if (!add) add = 7; d.setDate(d.getDate() + add); return iso(d); }
        const t = Date.parse(String(v)); if (!isNaN(t)) return iso(new Date(t));
        return '';
    }

    // ---------- pages ----------
    const pages = () => ws.pages;
    const get = (id) => ws.pages[id] || null;
    const live = (p) => p && !p.trashed;
    function children(parent) {
        return Object.values(ws.pages).filter((p) => (p.parent || null) === (parent || null) && !p.trashed).sort((a, b) => (a.pos || 0) - (b.pos || 0) || a.created - b.created);
    }
    function nextPos(parent) { const c = children(parent); return c.length ? (c[c.length - 1].pos || 0) + 1 : 0; }
    function createPage(o) {
        o = o || {};
        const parent = o.parent && get(o.parent) ? o.parent : null;
        const p = { id: uid('p'), type: ['design', 'chat', 'board'].includes(o.type) ? o.type : 'page', title: String(o.title || 'Untitled'), icon: o.icon || '', parent, pos: nextPos(parent), body: String(o.body || ''), created: now(), updated: now(), favorite: false, trashed: false, by: o.by || (FB.actor ? FB.actor.kind : 'you') };
        if (p.type === 'design' && o.design) p.design = { id: String(o.design.id), edit: o.design.edit || null, view: o.design.view || null };
        ws.pages[p.id] = p; changed('page-new', p.id); return p;
    }
    function updatePage(id, patch) {
        const p = get(id); if (!p) throw new Error('No page with id ' + id);
        for (const k of ['title', 'icon', 'body', 'favorite', 'cover', 'locked', 'tags', 'view', 'review', 'verify']) if (patch[k] !== undefined) p[k] = patch[k];
        p.updated = now(); changed('page-edit', id); return p;
    }
    function isAncestor(a, b) { let c = get(b); let n = 0; while (c && n++ < 50) { if (c.id === a) return true; c = get(c.parent); } return false; }
    function movePage(id, parent, index) {
        const p = get(id); if (!p) throw new Error('No page with id ' + id);
        parent = parent && get(parent) ? parent : null;
        if (parent && (parent === id || isAncestor(id, parent))) throw new Error('A page cannot go inside itself.');
        p.parent = parent;
        const sib = children(parent).filter((x) => x.id !== id);
        const at = index == null ? sib.length : Math.max(0, Math.min(sib.length, index));
        sib.splice(at, 0, p); sib.forEach((x, i) => { x.pos = i; });
        p.updated = now(); changed('page-move', id); return p;
    }
    function descendants(id, out) { out = out || []; for (const c of Object.values(ws.pages)) if (c.parent === id) { out.push(c.id); descendants(c.id, out); } return out; }
    function trashPage(id) { const p = get(id); if (!p) return; for (const x of [id].concat(descendants(id))) { ws.pages[x].trashed = true; ws.pages[x].trashedAt = now(); } changed('page-trash', id); }
    function restorePage(id) {
        const p = get(id); if (!p) return;
        if (p.parent && (!get(p.parent) || get(p.parent).trashed)) p.parent = null;
        for (const x of [id].concat(descendants(id))) { ws.pages[x].trashed = false; delete ws.pages[x].trashedAt; } changed('page-restore', id);
    }
    function deleteForever(id) { for (const x of [id].concat(descendants(id))) delete ws.pages[x]; changed('page-delete', id); }
    function emptyTrash() { for (const p of Object.values(ws.pages)) if (p.trashed) delete ws.pages[p.id]; changed('page-delete'); }
    function duplicate(id) {
        const p = get(id); if (!p) return null;
        const map = {};
        const copy = (src, parent) => {
            const n = clone(src); n.id = uid('p'); n.parent = parent; n.title = (parent === src.parent ? src.title + ' (copy)' : src.title); n.created = n.updated = now(); n.favorite = false; map[src.id] = n.id;
            if (n.rows) n.rows.forEach((r) => { r.id = uid('r'); });
            ws.pages[n.id] = n; if (parent === src.parent) n.pos = nextPos(parent);
            for (const c of children(src.id)) copy(c, n.id);
            return n;
        };
        const n = copy(p, p.parent); changed('page-new', n.id); return n;
    }
    const pathOf = (id) => { const out = []; let c = get(id), n = 0; while (c && n++ < 50) { out.unshift(c); c = get(c.parent); } return out; };

    // ---------- databases ----------
    function defProps() { return [{ id: 'title', name: 'Name', type: 'title' }]; }
    function normProp(o) {
        const type = PROP_TYPES.includes(o.type) ? o.type : 'text';
        const p = { id: o.id || uid('c'), name: String(o.name || 'Property'), type };
        if (type === 'select' || type === 'multi' || type === 'status') {
            let opts = (o.options || []).map((x, i) => (typeof x === 'string' ? { name: x, color: COLORS[(i + 1) % COLORS.length] } : { name: String(x.name), color: x.color || COLORS[(i + 1) % COLORS.length] }));
            if (type === 'status' && !opts.length) opts = clone(STATUS_DEFAULT);
            p.options = opts;
        }
        if (type === 'formula') p.expr = String(o.expr || '');
        if (type === 'relation') p.db = String(o.db || '');
        if (type === 'rollup') { p.rel = String(o.rel || ''); p.target = String(o.target || ''); p.fn = ['count', 'sum', 'avg', 'min', 'max', 'list', 'percent'].includes(o.fn) ? o.fn : 'count'; }
        return p;
    }
    function createDatabase(o) {
        o = o || {};
        const parent = o.parent && get(o.parent) ? o.parent : null;
        const props = defProps();
        for (const x of o.properties || []) { if (x.type === 'title') { props[0].name = x.name || 'Name'; continue; } props.push(normProp(x)); }
        const db = { id: uid('p'), type: 'database', title: String(o.title || 'Untitled database'), icon: o.icon || '', parent, pos: nextPos(parent), props, rows: [], views: [{ id: uid('v'), name: 'Table', type: 'table', sorts: [], filters: [] }], created: now(), updated: now(), favorite: false, trashed: false, body: String(o.body || ''), kind: o.kind || '', by: o.by || 'you' };
        const sel = props.find((p) => p.type === 'status') || props.find((p) => p.type === 'select');
        if (sel) db.views.push({ id: uid('v'), name: 'Board', type: 'board', group: sel.id, sorts: [], filters: [] });
        if (props.some((p) => p.type === 'date')) db.views.push({ id: uid('v'), name: 'Calendar', type: 'calendar', date: props.find((p) => p.type === 'date').id, sorts: [], filters: [] });
        ws.pages[db.id] = db;
        if (o.rows) addRows(db.id, o.rows, true);
        changed('page-new', db.id); return db;
    }
    const dbOf = (id) => { const d = get(id); if (!d || d.type !== 'database') throw new Error('That is not a database: ' + id); return d; };
    function findDb(ref) {   // an id or a (partial) title
        if (!ref) return null; const d = get(ref); if (d && d.type === 'database') return d;
        const q = String(ref).toLowerCase(); const all = Object.values(ws.pages).filter((p) => p.type === 'database' && !p.trashed);
        return all.find((p) => p.title.toLowerCase() === q) || all.find((p) => p.title.toLowerCase().includes(q)) || null;
    }
    function findPage(ref) {
        if (!ref) return null; const d = get(ref); if (d) return d;
        const q = String(ref).toLowerCase().trim(); const all = Object.values(ws.pages).filter((p) => !p.trashed);
        return all.find((p) => p.title.toLowerCase() === q) || all.find((p) => p.title.toLowerCase().includes(q)) || null;
    }
    const propBy = (db, ref) => { if (ref == null) return null; const q = String(ref).toLowerCase(); return db.props.find((p) => p.id === ref) || db.props.find((p) => p.name.toLowerCase() === q) || null; };
    function addProp(dbId, o) {
        const db = dbOf(dbId); const p = normProp(o);
        if (db.props.some((x) => x.name.toLowerCase() === p.name.toLowerCase())) throw new Error('This database already has a property named ' + p.name);
        db.props.push(p); db.updated = now();
        if (p.type === 'date' && !db.views.some((v) => v.type === 'calendar')) db.views.push({ id: uid('v'), name: 'Calendar', type: 'calendar', date: p.id, sorts: [], filters: [] });
        if ((p.type === 'status' || p.type === 'select') && !db.views.some((v) => v.type === 'board')) db.views.push({ id: uid('v'), name: 'Board', type: 'board', group: p.id, sorts: [], filters: [] });
        changed('db-edit', dbId); return p;
    }
    function removeProp(dbId, propId) { const db = dbOf(dbId); const p = propBy(db, propId); if (!p || p.type === 'title') return; db.props = db.props.filter((x) => x.id !== p.id); db.rows.forEach((r) => { delete r.cells[p.id]; }); db.updated = now(); changed('db-edit', dbId); }
    // makes a value fit its property (a select gets a new option when it is new, a date understands "tomorrow", a checkbox understands "yes")
    function coerce(db, prop, v) {
        if (v === undefined) return undefined;
        switch (prop.type) {
            case 'formula': case 'rollup': return undefined;
            case 'relation': {
                const t = get(prop.db); if (!t || t.type !== 'database') return [];
                const arr = Array.isArray(v) ? v : String(v == null ? '' : v).split(/\s*;\s*|\s*,\s*/).filter(Boolean);
                return arr.map((x) => { const q = String(x).toLowerCase(); const r = t.rows.find((y) => y.id === x) || t.rows.find((y) => String(y.cells.title).toLowerCase() === q); return r ? r.id : null; }).filter(Boolean);
            }
            case 'title': case 'text': case 'url': case 'email': return v == null ? '' : String(v);
            case 'number': { if (v === '' || v == null) return null; const n = Number(String(v).replace(/[, ]/g, '')); return isNaN(n) ? null : n; }
            case 'checkbox': return v === true || /^(true|yes|y|1|done|checked|x)$/i.test(String(v));
            case 'date': return parseDate(v);
            case 'select': case 'status': {
                if (v == null || v === '') return '';
                const s = String(v); let o = prop.options.find((x) => x.name.toLowerCase() === s.toLowerCase());
                if (!o) { o = { name: s, color: COLORS[(prop.options.length + 1) % COLORS.length] }; prop.options.push(o); }
                return o.name;
            }
            case 'multi': {
                const arr = Array.isArray(v) ? v : String(v == null ? '' : v).split(/\s*,\s*/).filter(Boolean);
                return arr.map((s) => { s = String(s); let o = prop.options.find((x) => x.name.toLowerCase() === s.toLowerCase()); if (!o) { o = { name: s, color: COLORS[(prop.options.length + 1) % COLORS.length] }; prop.options.push(o); } return o.name; });
            }
        }
        return v;
    }
    function addRows(dbId, list, quiet) {
        const db = dbOf(dbId); const out = [];
        for (const item of list || []) {
            const r = { id: uid('r'), cells: {}, body: '', created: now(), updated: now() };
            const src = item && item.cells ? item.cells : item || {};
            for (const [k, v] of Object.entries(src)) { if (k === 'body' || k === '_body') { r.body = String(v); continue; } const p = propBy(db, k) || (k.toLowerCase() === 'title' || k.toLowerCase() === 'name' ? db.props[0] : null); if (p) r.cells[p.id] = coerce(db, p, v); }
            for (const p of db.props) if (r.cells[p.id] === undefined) r.cells[p.id] = p.type === 'checkbox' ? false : p.type === 'multi' || p.type === 'relation' ? [] : p.type === 'number' ? null : '';
            if (!r.cells.title) r.cells.title = r.cells.title || '';
            for (const p of db.props) if (p.type === 'status' && !r.cells[p.id] && p.options[0]) r.cells[p.id] = p.options[0].name;
            db.rows.push(r); out.push(r);
        }
        db.updated = now(); if (!quiet) changed('db-rows', dbId); return out;
    }
    function updateRow(dbId, rowId, set, quiet) {
        const db = dbOf(dbId); const r = db.rows.find((x) => x.id === rowId); if (!r) throw new Error('No row ' + rowId);
        const stP = db.kind === 'tasks' ? propBy(db, 'Status') : null; const wasDone = stP && r.cells[stP.id] === 'Done';
        for (const [k, v] of Object.entries(set || {})) { if (k === 'body' || k === '_body') { r.body = String(v); continue; } const p = propBy(db, k); if (p) r.cells[p.id] = coerce(db, p, v); }
        r.updated = now(); db.updated = now();
        if (stP && !wasDone && r.cells[stP.id] === 'Done') recur(db, r);
        if (!quiet) changed('db-rows', dbId); return r;
    }
    // a task that repeats makes its next copy when it is finished
    function nextDate(iso, rule) {
        const d = new Date(iso + 'T12:00:00'); if (isNaN(d)) return ''; const n = (x) => { d.setDate(d.getDate() + x); };
        if (rule === 'Daily') n(1); else if (rule === 'Weekdays') { do { n(1); } while (d.getDay() === 0 || d.getDay() === 6); } else if (rule === 'Weekly') n(7); else if (rule === 'Monthly') d.setMonth(d.getMonth() + 1); else return '';
        return iso_(d);
    }
    function recur(db, r) {
        const rep = propBy(db, 'Repeat'), due = propBy(db, 'Due'), st = propBy(db, 'Status'); if (!rep || !r.cells[rep.id] || !due) return;
        let base = r.cells[due.id] || today(); let nx = nextDate(base, r.cells[rep.id]); if (!nx) return; while (nx < today()) nx = nextDate(nx, r.cells[rep.id]) || today();
        const copy = { id: uid('r'), cells: Object.assign({}, r.cells, { [due.id]: nx, [st.id]: st.options[0].name }), body: r.body || '', created: now(), updated: now() };
        db.rows.push(copy);
    }
    const iso_ = (d) => iso(d);
    function deleteRows(dbId, ids) { const db = dbOf(dbId); const set = new Set(ids); const n = db.rows.length; db.rows = db.rows.filter((r) => !set.has(r.id)); db.updated = now(); changed('db-rows', dbId); return n - db.rows.length; }
    const rowTitle = (db, r) => String(r.cells.title || '') || 'Untitled';
    // human-readable value of a cell
    function show(db, prop, v) {
        if (v == null || v === '') return '';
        if (prop.type === 'checkbox') return v ? 'Yes' : 'No';
        if (Array.isArray(v)) return v.join(', ');
        return String(v);
    }
    const cv = (db, p, r) => (FB.cellVal ? FB.cellVal(db, p, r) : r.cells[p.id]);
    const showCell = (db, p, r) => show(db, p, cv(db, p, r));
    function rowToObject(db, r) { const o = { id: r.id }; for (const p of db.props) { const v = cv(db, p, r); if (v !== '' && v != null && !(Array.isArray(v) && !v.length)) o[p.name] = v; } if (r.body) o._hasBody = true; return o; }
    // rules: [{prop, op, value}], ops: contains is is_not gt lt gte lte before after on empty not_empty checked unchecked
    function match(db, r, f) {
        const p = propBy(db, f.prop); if (!p) return true;
        let v = cv(db, p, r); const op = f.op || 'contains';
        const val = f.value; const sv = String(Array.isArray(v) ? v.join(', ') : v == null ? '' : v).toLowerCase(); const q = String(val == null ? '' : val).toLowerCase();
        const empty = v == null || v === '' || (Array.isArray(v) && !v.length) || v === false;
        switch (op) {
            case 'contains': return sv.includes(q);
            case 'not_contains': return !sv.includes(q);
            case 'is': case 'equals': case '=': if (p.type === 'date') return v === parseDate(val); if (p.type === 'multi') return (v || []).map((x) => x.toLowerCase()).includes(q); return sv === q;
            case 'is_not': case '!=': if (p.type === 'multi') return !(v || []).map((x) => x.toLowerCase()).includes(q); if (p.type === 'date') return v !== parseDate(val); return sv !== q;
            case 'gt': case '>': return p.type === 'date' ? v > parseDate(val) : Number(v) > Number(val);
            case 'lt': case '<': return p.type === 'date' ? !!v && v < parseDate(val) : Number(v) < Number(val);
            case 'gte': case '>=': return p.type === 'date' ? v >= parseDate(val) : Number(v) >= Number(val);
            case 'lte': case '<=': return p.type === 'date' ? !!v && v <= parseDate(val) : Number(v) <= Number(val);
            case 'before': return !!v && v < parseDate(val);
            case 'after': return !!v && v > parseDate(val);
            case 'on': return v === parseDate(val);
            case 'empty': return empty;
            case 'not_empty': return !empty;
            case 'checked': return v === true;
            case 'unchecked': return !v;
        }
        return true;
    }
    function query(dbId, o) {
        o = o || {}; const db = dbOf(dbId);
        let rows = db.rows.filter((r) => (o.filters || []).every((f) => match(db, r, f)));
        if (o.search) { const q = String(o.search).toLowerCase(); rows = rows.filter((r) => db.props.some((p) => String(showCell(db, p, r)).toLowerCase().includes(q)) || (r.body || '').toLowerCase().includes(q)); }
        const sorts = o.sorts || [];
        if (sorts.length) rows = rows.slice().sort((a, b) => {
            for (const s of sorts) {
                const p = propBy(db, s.prop); if (!p) continue; let x = cv(db, p, a), y = cv(db, p, b);
                if (p.type === 'select' || p.type === 'status') { x = p.options.findIndex((q) => q.name === x); y = p.options.findIndex((q) => q.name === y); }
                const e1 = x == null || x === '' || x === -1, e2 = y == null || y === '' || y === -1;
                if (e1 !== e2) return e1 ? 1 : -1;
                let c = typeof x === 'number' && typeof y === 'number' ? x - y : String(Array.isArray(x) ? x.join() : x).localeCompare(String(Array.isArray(y) ? y.join() : y), undefined, { numeric: true, sensitivity: 'base' });
                if (c) return s.dir === 'desc' ? -c : c;
            }
            return 0;
        });
        return rows;
    }
    // ready-made views of the task list: what is due today, what is late, what is coming, what is done
    function ensureTaskViews(db) {
        const have = new Set(db.views.map((v) => v.name)); let added = false;
        const mk = (name, type, filters, sorts, extra) => { if (have.has(name)) return; db.views.push(Object.assign({ id: uid('v'), name, type, filters, sorts: sorts || [] }, extra || {})); added = true; };
        if (!propBy(db, 'Status') || !propBy(db, 'Due')) return;
        mk('Today', 'list', [{ prop: 'Status', op: 'is_not', value: 'Done' }, { prop: 'Due', op: 'lte', value: 'today' }], [{ prop: 'Due', dir: 'asc' }]);
        mk('Overdue', 'list', [{ prop: 'Status', op: 'is_not', value: 'Done' }, { prop: 'Due', op: 'before', value: 'today' }], [{ prop: 'Due', dir: 'asc' }]);
        mk('This week', 'list', [{ prop: 'Status', op: 'is_not', value: 'Done' }, { prop: 'Due', op: 'gte', value: 'today' }, { prop: 'Due', op: 'lte', value: '+7d' }], [{ prop: 'Due', dir: 'asc' }]);
        mk('Done', 'list', [{ prop: 'Status', op: 'is', value: 'Done' }], [{ prop: 'Due', dir: 'desc' }]);
        const due = propBy(db, 'Due'); mk('Calendar', 'calendar', [], [], { date: due.id });
        if (added) { db.updated = now(); save(); }
    }
    function ensureTasks() {
        let db = Object.values(ws.pages).find((p) => p.kind === 'tasks' && !p.trashed);
        if (db) { ensureTaskViews(db); return db; }
        db = createDatabase({ title: 'Tasks', icon: 'list-checks', kind: 'tasks', properties: [{ name: 'Name', type: 'title' }, { name: 'Status', type: 'status' }, { name: 'Due', type: 'date' }, { name: 'Priority', type: 'select', options: [{ name: 'Low', color: 'gray' }, { name: 'Medium', color: 'orange' }, { name: 'High', color: 'red' }] }, { name: 'Project', type: 'text' }, { name: 'Assignee', type: 'select' }, { name: 'Repeat', type: 'select', options: [{ name: 'Daily', color: 'blue' }, { name: 'Weekdays', color: 'blue' }, { name: 'Weekly', color: 'green' }, { name: 'Monthly', color: 'purple' }] }] });
        db.views[0].sorts = [{ prop: 'Due', dir: 'asc' }]; return db;
    }

    // ---------- files (anything the AI or you writes: .kd, .md, .csv, .json, .html, ...) ----------
    const MIME = { kd: 'text/plain', md: 'text/markdown', txt: 'text/plain', csv: 'text/csv', json: 'application/json', html: 'text/html', css: 'text/css', js: 'text/javascript', svg: 'image/svg+xml', xml: 'application/xml', yaml: 'text/yaml', yml: 'text/yaml' };
    const extOf = (n) => (/\.([a-z0-9]+)$/i.exec(n) || [, ''])[1].toLowerCase();
    function cleanName(n) { return String(n || 'untitled.txt').replace(/[\\:*?"<>|]/g, '-').replace(/^\/+/, '').replace(/\/{2,}/g, '/').slice(0, 160); }
    function writeFile(name, content, opts) {
        name = cleanName(name); opts = opts || {};
        const f = Object.values(ws.files).find((x) => x.name.toLowerCase() === name.toLowerCase());
        if (f) { f.content = opts.append ? f.content + String(content) : String(content); f.updated = now(); changed('file', f.id); return { file: f, created: false }; }
        const n = { id: uid('f'), name, mime: MIME[extOf(name)] || 'text/plain', content: String(content), created: now(), updated: now(), by: opts.by || 'you' };
        ws.files[n.id] = n; changed('file', n.id); return { file: n, created: true };
    }
    const findFile = (ref) => ws.files[ref] || Object.values(ws.files).find((f) => f.name.toLowerCase() === String(ref).toLowerCase()) || null;
    const listFiles = () => Object.values(ws.files).sort((a, b) => a.name.localeCompare(b.name));
    function deleteFile(ref) { const f = findFile(ref); if (!f) return false; delete ws.files[f.id]; changed('file', f.id); return true; }

    // ---------- workflows ----------
    function saveWorkflow(w) { if (!w.id) w.id = uid('w'); w.created = w.created || now(); w.runs = w.runs || []; ws.workflows[w.id] = w; changed('workflow', w.id); return w; }
    const workflows = () => Object.values(ws.workflows).sort((a, b) => a.created - b.created);
    function deleteWorkflow(id) { delete ws.workflows[id]; changed('workflow', id); }

    // ---------- comments (shared notes on a page; @name mentions people and agents) ----------
    function addComment(o) {
        if (!ws.comments) ws.comments = {}; const p = get(o.page); if (!p) throw new Error('No page with id ' + o.page);
        const text = String(o.text || '').trim(); if (!text) throw new Error('The comment is empty');
        const c = { id: uid('c'), page: p.id, text: text.slice(0, 4000), by: o.by || (FB.actor ? { k: FB.actor.kind, n: FB.actor.name } : { k: 'user', n: 'you' }), at: now(), resolved: false, mentions: (text.match(/@[\w.-]+/g) || []).map((x) => x.slice(1).toLowerCase()) };
        ws.comments[c.id] = c; changed('comment', p.id); return c;
    }
    // ---------- team chat (a page of type 'chat' is a room; every message is its own synced item) ----------
    function sendMessage(o) {
        if (!ws.messages) ws.messages = {}; const p = get(o.page); if (!p || p.type !== 'chat') throw new Error('No chat room with id ' + o.page);
        const text = String(o.text || '').trim(); if (!text) throw new Error('The message is empty');
        const m = { id: uid('m'), page: p.id, text: text.slice(0, 4000), by: o.by || (FB.actor ? { k: FB.actor.kind, n: FB.actor.name } : { k: 'user', n: 'you' }), at: now(), mentions: (text.match(/@[\w.-]+/g) || []).map((x) => x.slice(1).toLowerCase()) };
        ws.messages[m.id] = m; changed('msg', p.id); if (FB.cloud && FB.cloud.fast) FB.cloud.fast(); return m;
    }
    const messagesOf = (pageId) => Object.values(ws.messages || {}).filter((m) => m.page === pageId).sort((a, b) => a.at - b.at || (a.id < b.id ? -1 : 1));
    function setMessage(id, patch) { const m = ws.messages && ws.messages[id]; if (!m) return null; Object.assign(m, patch); changed('msg', m.page); if (FB.cloud && FB.cloud.fast) FB.cloud.fast(); return m; }
    function deleteMessage(id) { const m = ws.messages && ws.messages[id]; if (!m) return; delete ws.messages[id]; changed('msg', m.page); if (FB.cloud && FB.cloud.fast) FB.cloud.fast(); }
    const commentsOf = (pageId) => Object.values(ws.comments || {}).filter((c) => c.page === pageId).sort((a, b) => a.at - b.at);
    function setComment(id, patch) { const c = ws.comments && ws.comments[id]; if (!c) return null; Object.assign(c, patch); changed('comment', c.page); return c; }
    function deleteComment(id) { const c = ws.comments && ws.comments[id]; if (!c) return; delete ws.comments[id]; changed('comment', c.page); }

    // ---------- search ----------
    function search(q, limit) {
        q = String(q || '').toLowerCase().trim(); if (!q) return [];
        const out = [];
        for (const p of Object.values(ws.pages)) {
            if (p.trashed) continue;
            const t = p.title.toLowerCase(); let score = 0, snip = '';
            if (t === q) score += 100; else if (t.startsWith(q)) score += 60; else if (t.includes(q)) score += 40;
            const b = (p.body || '').toLowerCase(); const i = b.indexOf(q);
            if (i >= 0) { score += 10; snip = p.body.slice(Math.max(0, i - 40), i + 80).replace(/\s+/g, ' '); }
            if (p.type === 'database') for (const r of p.rows) { const rt = String(r.cells.title || '').toLowerCase(); if (rt.includes(q) || (r.body || '').toLowerCase().includes(q)) { out.push({ kind: 'row', db: p.id, id: r.id, title: rowTitle(p, r), in: p.title, score: 20 }); } }
            if (score) out.push({ kind: p.type, id: p.id, title: p.title, icon: p.icon, snippet: snip, score });
        }
        for (const f of Object.values(ws.files)) if (f.name.toLowerCase().includes(q) || f.content.toLowerCase().includes(q)) out.push({ kind: 'file', id: f.id, title: f.name, score: 15 });
        return out.sort((a, b) => b.score - a.score).slice(0, limit || 30);
    }
    // pages that point at this one with [[Title]]
    function backlinks(id) {
        const p = get(id); if (!p) return []; const t = p.title.toLowerCase();
        return Object.values(ws.pages).filter((x) => !x.trashed && x.id !== id && (x.body || '').toLowerCase().includes('[[' + t + ']]'));
    }

    // ---------- AI undo: a snapshot before the AI changes anything ----------
    const snapshot = () => { snap = JSON.stringify(ws); return snap.length; };
    const hasSnapshot = () => !!snap;
    function restoreSnapshot() { if (!snap) return false; ws = JSON.parse(snap); snap = null; flush(); emit('restore'); if (FB.cloud && FB.cloud.dirty) FB.cloud.dirty(); return true; }

    // ---------- import / export ----------
    function csvEscape(s) { s = String(s == null ? '' : s); return /[",\n\r]/.test(s) ? '"' + s.replace(/"/g, '""') + '"' : s; }
    function toCSV(db) {
        const head = db.props.map((p) => csvEscape(p.name)).join(',');
        const lines = db.rows.map((r) => db.props.map((p) => csvEscape(showCell(db, p, r))).join(','));
        return [head].concat(lines).join('\n') + '\n';
    }
    function parseCSV(text) {
        const rows = []; let row = [], cur = '', q = false;
        for (let i = 0; i < text.length; i++) {
            const c = text[i];
            if (q) { if (c === '"') { if (text[i + 1] === '"') { cur += '"'; i++; } else q = false; } else cur += c; }
            else if (c === '"') q = true; else if (c === ',') { row.push(cur); cur = ''; } else if (c === '\n') { row.push(cur); rows.push(row); row = []; cur = ''; } else if (c !== '\r') cur += c;
        }
        if (cur !== '' || row.length) { row.push(cur); rows.push(row); }
        return rows.filter((r) => r.some((x) => x !== ''));
    }
    // guesses property types from the values
    function fromCSV(title, text, parent) {
        const t = parseCSV(text); if (!t.length) throw new Error('That file is empty.');
        const head = t[0], body = t.slice(1);
        const props = head.map((h, i) => {
            const vals = body.map((r) => r[i]).filter((x) => x !== '' && x != null);
            let type = 'text';
            if (i === 0) type = 'title';
            else if (vals.length && vals.every((v) => /^-?[\d,.]+$/.test(v))) type = 'number';
            else if (vals.length && vals.every((v) => /^\d{4}-\d{2}-\d{2}/.test(v))) type = 'date';
            else if (vals.length && vals.every((v) => /^(true|false|yes|no)$/i.test(v))) type = 'checkbox';
            else if (vals.length > 3 && new Set(vals).size <= Math.max(3, vals.length / 3) && vals.every((v) => v.length < 24)) type = 'select';
            return { name: h || 'Column ' + (i + 1), type };
        });
        const db = createDatabase({ title, properties: props, parent });
        addRows(db.id, body.map((r) => { const o = {}; props.forEach((p, i) => { o[p.name] = r[i]; }); return o; }));
        return db;
    }
    function exportWorkspace() { return JSON.stringify({ flowbin: 1, exported: new Date().toISOString(), workspace: ws }); }
    function importWorkspace(text, merge) {
        const d = JSON.parse(text); const w = d.workspace || d; if (!w.pages) throw new Error('That is not a Flowbin file.');
        if (merge) { Object.assign(ws.pages, w.pages); Object.assign(ws.files, w.files || {}); Object.assign(ws.workflows, w.workflows || {}); } else ws = Object.assign(blank(), w);
        flush(); emit('restore'); if (FB.cloud && FB.cloud.dirty) FB.cloud.dirty(); if (FB.cloud && FB.cloud.dirty) FB.cloud.dirty();
    }
    // signed-in people keep their workspace under their own key; the cloud sync swaps whole workspaces in here
    const useStorageKey = (k) => { KEY = k; };
    function replaceWorkspace(w, keepChats) {
        const chats = keepChats && ws ? ws.chats : [];
        ws = Object.assign(blank(), w); ws.chats = chats || []; ws.files = ws.files || {}; ws.workflows = ws.workflows || {}; ws.settings = ws.settings || {};
        clearTimeout(saveT); try { localStorage.setItem(KEY, JSON.stringify(ws)); } catch (e) { emit('quota', e); }
        emit('restore');
    }
    const cloudCopy = () => Object.assign({}, ws, { chats: [] });   // AI chats stay on the device
    function reset() { ws = blank(); if (FB.seed) FB.seed(); flush(); emit('restore'); if (FB.cloud && FB.cloud.dirty) FB.cloud.dirty(); }

    Object.assign(FB, {
        load, flush, subscribe: (f) => { subs.add(f); return () => subs.delete(f); }, emit, changed, ws: () => ws, uid, now, clone, iso, today, parseDate, PROP_TYPES, COLORS,
        pages, get, live, children, createPage, updatePage, movePage, trashPage, restorePage, deleteForever, emptyTrash, duplicate, pathOf, descendants,
        createDatabase, findDb, findPage, propBy, addProp, removeProp, coerce, addRows, updateRow, deleteRows, rowTitle, show, showCell, cellVal0: cv, rowToObject, query, match, ensureTasks, normProp,
        writeFile, findFile, listFiles, deleteFile, extOf, cleanName, saveWorkflow, workflows, deleteWorkflow, search, backlinks, snapshot, hasSnapshot, restoreSnapshot,
        sendMessage, messagesOf, setMessage, deleteMessage, addComment, commentsOf, setComment, deleteComment, attach: (w) => { ws = w; ws.comments = ws.comments || {}; ws.messages = ws.messages || {}; ws.shapes = ws.shapes || {}; ws.files = ws.files || {}; ws.workflows = ws.workflows || {}; ws.settings = ws.settings || {}; return ws; }, actor: null,
        useStorageKey, replaceWorkspace, cloudCopy, storageKey: () => KEY,
        toCSV, parseCSV, fromCSV, exportWorkspace, importWorkspace, reset,
        settings: () => ws.settings, setSetting: (k, v) => { ws.settings[k] = v; changed('settings'); }
    });
})(typeof window !== 'undefined' ? window : globalThis);
