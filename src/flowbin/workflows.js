/* Flowbin workflows (Unlicense / CC0): automations made of a trigger and steps. They run in this browser while Flowbin is open
   (schedules catch up once when you come back). The AI can build, edit and run them with the same tools you use. */
(function (root) {
    'use strict';
    const FB = root.Flowbin;
    const STEP_TYPES = ['create_page', 'add_row', 'update_rows', 'create_task', 'append_to_page', 'write_file', 'notify', 'ai', 'http', 'condition', 'wait'];
    class StopFlow extends Error {}
    const TRIGGERS = ['manual', 'schedule', 'row_added', 'row_changed', 'page_created'];
    const DAYS = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];
    let busy = 0;

    function cleanTrigger(t) {
        t = Object.assign({}, t || {}); if (!TRIGGERS.includes(t.type)) t.type = 'manual';
        if (t.type === 'schedule') {
            t.every = ['hour', 'day', 'weekday', 'week', 'month'].includes(t.every) ? t.every : 'day';
            t.time = /^\d{1,2}:\d{2}$/.test(t.time || '') ? t.time : '09:00';
            if (t.every === 'week') t.day = DAYS.includes(String(t.day || '').toLowerCase()) ? String(t.day).toLowerCase() : 'monday';
            if (t.every === 'month') t.date = Math.max(1, Math.min(28, parseInt(t.date, 10) || 1));
        }
        if ((t.type === 'row_added' || t.type === 'row_changed')) { const d = FB.findDb(t.db); if (!d) throw new Error('The trigger needs a database (db) that exists'); t.db = d.id; }
        return t;
    }
    function cleanSteps(steps) {
        if (!Array.isArray(steps) || !steps.length) throw new Error('A workflow needs at least one step');
        return steps.map((s, i) => {
            if (!s || !STEP_TYPES.includes(s.type)) throw new Error('Step ' + (i + 1) + ' has an unknown type "' + (s && s.type) + '". Use: ' + STEP_TYPES.join(', '));
            return Object.assign({}, s);
        });
    }
    function nextRun(w, from) {
        const t = w.trigger; if (t.type !== 'schedule') return null;
        const f = from || Date.now(); const d = new Date(f);
        if (t.every === 'hour') return f + 3600 * 1000;
        const [h, m] = t.time.split(':').map(Number); d.setHours(h, m, 0, 0);
        const ok = (x) => x.getTime() > f && (t.every !== 'weekday' || (x.getDay() > 0 && x.getDay() < 6)) && (t.every !== 'week' || DAYS[x.getDay()] === t.day) && (t.every !== 'month' || x.getDate() === t.date);
        for (let n = 0; n < 400 && !ok(d); n++) { d.setDate(d.getDate() + 1); d.setHours(h, m, 0, 0); }
        return d.getTime();
    }
    function find(ref) { const all = FB.workflows(); const q = String(ref || '').toLowerCase(); return all.find((w) => w.id === ref) || all.find((w) => w.name.toLowerCase() === q) || all.find((w) => w.name.toLowerCase().includes(q)) || null; }

    function fill(v, ctx) {
        if (typeof v !== 'string') return v;
        return v.replace(/\{\{\s*([^}]+?)\s*\}\}/g, (all, k) => {
            const d = new Date();
            if (k === 'date') return FB.today();
            if (k === 'time') return d.toTimeString().slice(0, 5);
            if (k === 'weekday') return d.toLocaleDateString('en-US', { weekday: 'long' });
            if (k === 'prev') return ctx.prev == null ? '' : String(ctx.prev);
            if (k.startsWith('trigger.')) { const x = ctx.trigger && ctx.trigger[k.slice(8)]; return x == null ? '' : Array.isArray(x) ? x.join(', ') : String(x); }
            return all;
        });
    }
    const fillObj = (o, ctx) => { if (Array.isArray(o)) return o.map((x) => fillObj(x, ctx)); if (o && typeof o === 'object') { const r = {}; for (const [k, v] of Object.entries(o)) r[k] = fillObj(v, ctx); return r; } return fill(o, ctx); };

    async function runStep(s, ctx, depth) {
        const T = FB.tools; const x = fillObj(s, ctx);
        const call = async (name, input) => { const r = await T.run(name, input); if (r.error) throw new Error(r.error); return r; };
        switch (s.type) {
            case 'create_page': { const r = await call('create_page', { title: x.title || 'Untitled', body: x.body, parent: x.parent, icon: x.icon }); FB.get(r.id).by = 'workflow'; return r.title; }
            case 'add_row': { const r = await call('add_rows', { database: x.db, rows: [x.cells || {}] }); return r.added + ' row'; }
            case 'update_rows': { const r = await call('update_rows', { database: x.db, filters: x.filters, rows: x.rows, set: x.set || {} }); return r.updated + ' rows updated'; }
            case 'create_task': { const r = await call('create_task', { title: x.title, due: x.due, priority: x.priority, project: x.project, notes: x.notes }); return r.task; }
            case 'append_to_page': { const r = await call('append_to_page', { page: x.page, text: x.text, position: x.position }); return r.title; }
            case 'write_file': { const r = await call('write_file', { name: x.name, content: x.content, append: x.append }); return r.file; }
            case 'notify': { FB.notify(String(x.text || 'Workflow finished')); return x.text; }
            case 'http': {
                const url = String(x.url || ''); if (!/^https:\/\//i.test(url)) throw new Error('The web request needs an https:// address');
                const ctl = new AbortController(); const to = setTimeout(() => ctl.abort(), 15000); const method = String(x.method || 'GET').toUpperCase(); const headers = {}; String(x.headers || '').split('\n').forEach((l) => { const i = l.indexOf(':'); if (i > 0) headers[l.slice(0, i).trim()] = l.slice(i + 1).trim(); });
                try { const res = await fetch(url, { method, headers, body: method === 'GET' || method === 'HEAD' ? undefined : String(x.body || ''), signal: ctl.signal }); const txt = await res.text(); if (!res.ok) throw new Error('The address answered ' + res.status); return txt.slice(0, 4000); }
                catch (e) { throw new Error(e.name === 'AbortError' ? 'The web request took too long' : 'The web request failed: ' + e.message); } finally { clearTimeout(to); }
            }
            case 'condition': {
                const l = String(x.left == null ? '' : x.left), r = String(x.right == null ? '' : x.right); const ln = parseFloat(l), rn = parseFloat(r); let ok;
                switch (x.op) { case 'equals': ok = l.trim().toLowerCase() === r.trim().toLowerCase(); break; case 'not_equals': ok = l.trim().toLowerCase() !== r.trim().toLowerCase(); break; case 'empty': ok = !l.trim(); break; case 'not_empty': ok = !!l.trim(); break; case 'gt': ok = ln > rn; break; case 'lt': ok = ln < rn; break; default: ok = l.toLowerCase().includes(r.toLowerCase()); }
                if (!ok) throw new StopFlow('Condition was not met, so the workflow stopped here'); return 'Condition met';
            }
            case 'wait': { const s = Math.max(0, Math.min(20, parseFloat(x.seconds) || 1)); await new Promise((res) => setTimeout(res, s * 1000)); return 'Waited ' + s + ' s'; }
            case 'ai': {
                if (!FB.agent || !FB.agent.hasKey()) throw new Error('The AI step needs an API key (Settings > AI)');
                if (depth > 2) throw new Error('Workflows started by workflows went too deep');
                const out = await FB.agent.runTask(String(x.prompt || ''), { context: ctx.trigger ? 'This workflow was started by: ' + JSON.stringify(ctx.trigger).slice(0, 1500) : '', depth });
                return out;
            }
        }
        throw new Error('Unknown step ' + s.type);
    }
    async function run(w, o) {
        o = o || {}; const depth = o.depth || 0; const log = []; let ok = true; const ctx = { trigger: o.trigger || null, prev: '' };
        busy++;
        try {
            for (let i = 0; i < w.steps.length; i++) {
                const s = w.steps[i];
                try { const r = await runStep(s, ctx, depth); ctx.prev = r; log.push({ step: i + 1, type: s.type, ok: true, text: String(r == null ? '' : r).slice(0, 300) }); }
                catch (e) { if (e instanceof StopFlow) { log.push({ step: i + 1, type: s.type, ok: true, text: e.message }); break; } ok = false; log.push({ step: i + 1, type: s.type, ok: false, text: e.message }); break; }
            }
        } finally { busy--; }
        w.runs = w.runs || []; w.runs.unshift({ at: Date.now(), ok, by: o.by || 'manual', log }); w.runs = w.runs.slice(0, 15); w.lastRun = Date.now();
        if (w.trigger.type === 'schedule') w.nextRun = nextRun(w, Date.now());
        FB.saveWorkflow(w);
        return { ok, log };
    }

    // ---------- triggers ----------
    const known = {};   // db id -> { rowId: updated }
    const dbSnap = (d) => { const m = {}; d.rows.forEach((r) => { m[r.id] = r.updated; }); return m; };
    function initKnown() { for (const p of Object.values(FB.pages())) if (p.type === 'database') known[p.id] = dbSnap(p); }
    function onEvent(kind, info) {
        if (kind === 'restore') { initKnown(); return; }
        if (busy) { if (kind === 'db-rows' && FB.get(info)) known[info] = dbSnap(FB.get(info)); return; }   // changes made BY a workflow never start another one (no loops)
        if (kind === 'db-rows') {
            const d = FB.get(info); if (!d || d.type !== 'database') return;
            const old = known[d.id] || {}; const added = d.rows.filter((r) => !(r.id in old)); const edited = d.rows.filter((r) => r.id in old && old[r.id] !== r.updated);
            known[d.id] = dbSnap(d);
            for (const w of FB.workflows()) if (w.enabled !== false && w.trigger.db === d.id) {
                if (w.trigger.type === 'row_added') added.forEach((r) => run(w, { by: 'trigger', trigger: Object.assign({ title: FB.rowTitle(d, r) }, FB.rowToObject(d, r)) }));
                if (w.trigger.type === 'row_changed') edited.forEach((r) => run(w, { by: 'trigger', trigger: Object.assign({ title: FB.rowTitle(d, r) }, FB.rowToObject(d, r)) }));
            }
        } else if (kind === 'page-new') {
            const p = FB.get(info); if (!p || p.by === 'workflow') return;
            if (p.type === 'database') known[p.id] = dbSnap(p);
            for (const w of FB.workflows()) if (w.enabled !== false && w.trigger.type === 'page_created') run(w, { by: 'trigger', trigger: { title: p.title, id: p.id, type: p.type } });
        }
    }
    function tick() {
        const t = Date.now();
        for (const w of FB.workflows()) {
            if (w.enabled === false || w.trigger.type !== 'schedule') continue;
            if (!w.nextRun) { w.nextRun = nextRun(w, t); FB.saveWorkflow(w); continue; }
            if (t >= w.nextRun) { w.nextRun = nextRun(w, t); run(w, { by: 'schedule' }); }   // one catch-up run when you were away
        }
    }
    function start() { initKnown(); FB.subscribe(onEvent); tick(); setInterval(tick, 30000); }

    // short sentence for the list: "Every weekday at 09:00"
    function triggerText(t) {
        if (t.type === 'manual') return 'Run by hand'; if (t.type === 'page_created') return 'When a page is created';
        if (t.type === 'row_added' || t.type === 'row_changed') { const d = FB.get(t.db); return (t.type === 'row_added' ? 'When a row is added to ' : 'When a row changes in ') + (d ? d.title : 'a database'); }
        if (t.every === 'hour') return 'Every hour'; if (t.every === 'day') return 'Every day at ' + t.time; if (t.every === 'weekday') return 'Every weekday at ' + t.time;
        if (t.every === 'week') return 'Every ' + t.day[0].toUpperCase() + t.day.slice(1) + ' at ' + t.time; return 'Monthly on day ' + t.date + ' at ' + t.time;
    }
    FB.workflowsApi = { cleanTrigger, cleanSteps, find, run, start, nextRun, triggerText, STEP_TYPES, TRIGGERS, DAYS, fill };
})(typeof window !== 'undefined' ? window : globalThis);
