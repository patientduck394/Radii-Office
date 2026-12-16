/* Flowbin extras, round two (Unlicense / CC0): Today (a daily note page), Habits (a weekly check grid with streaks), verified pages (a wiki owner
   says "this is right until ..."), open checkboxes sent to Tasks. Habits stay in this browser; the rest lives in the workspace. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico;
    const C = () => FB.cloud;
    const allPages = () => Object.values(FB.pages());
    const pad = (n) => String(n).padStart(2, '0');
    const iso = (d) => d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
    const fromIso = (s) => { const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(s || ''); return m ? new Date(+m[1], +m[2] - 1, +m[3]) : null; };
    const addDays = (d, n) => { const x = new Date(d.getFullYear(), d.getMonth(), d.getDate() + n); return x; };
    const WD = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'], MON = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const me = () => { const u = (C() && C().user) || {}; return { u: String(u.username || '').toLowerCase(), n: u.display || u.username || 'You' }; };
    const go = (hash) => { location.hash = hash; };
    const ro = () => { try { return !!C().readOnly(); } catch (e) { return false; } };

    /* ================= Today: one page a day under "Daily notes" ================= */
    const dailyOf = (day) => allPages().find((p) => !p.trashed && (p.tags || []).includes('daily') && String(p.title).startsWith(day));
    function dailyRoot() {
        let r = allPages().find((p) => !p.trashed && p.title === 'Daily notes' && !p.parent);
        if (!r) r = FB.createPage({ title: 'Daily notes', icon: 'calendar', body: 'One page for every day, made when you press **Today** in the sidebar. Each page lists what is due, a plan, and room for notes.' });
        return r;
    }
    async function dueLines(kind) {
        try {
            const r = await FB.tools.run('list_tasks', { due: kind });
            const rows = (r && (r.rows || r.tasks || r.items)) || [];
            return rows.map((x) => '- ' + (x.Name || x.name || x.title || 'Task') + (x.Due ? ' (' + x.Due + ')' : '')).slice(0, 15);
        } catch (e) { return []; }
    }
    async function openDay(d) {
        const day = iso(d); let p = dailyOf(day);
        if (!p) {
            if (ro()) { UI.toast('You can only read this workspace.', { bad: true }); return; }
            const title = day + ' ' + WD[d.getDay()];
            const isToday = day === iso(new Date());
            const due = isToday ? await dueLines('today') : [], late = isToday ? await dueLines('overdue') : [];
            const body = '## Plan\n\n*Write the three things that matter today as checkboxes, like `- [ ] Call Dana`.*\n\n' + (due.length ? '## Due today\n\n' + due.join('\n') + '\n\n' : '') + (late.length ? '## Late\n\n' + late.join('\n') + '\n\n' : '') + '## Notes\n\n\n## Done today\n\n';
            p = FB.createPage({ parent: dailyRoot().id, title, icon: 'sun', body });
            FB.updatePage(p.id, { tags: ['daily'] });
        }
        go('#/p/' + p.id);
    }
    UI.openToday = () => openDay(new Date());
    UI.dailyBar = function (p) {
        const d = (p.tags || []).includes('daily') ? fromIso(p.title) : null; if (!d) return null;
        const t = iso(new Date());
        return h('div', { class: 'dailybar' }, h('button', { class: 'btn sm', onclick: () => openDay(addDays(d, -1)) }, ico('arrow-left'), 'Yesterday'), h('span', { class: 'dbtitle', text: WD[d.getDay()] + ', ' + MON[d.getMonth()] + ' ' + d.getDate() + (iso(d) === t ? ' (today)' : '') }),
            iso(d) !== t ? h('button', { class: 'btn sm', onclick: () => UI.openToday() }, 'Today') : null, h('button', { class: 'btn sm', onclick: () => openDay(addDays(d, 1)) }, 'Tomorrow', ico('arrow-right')));
    };

    /* ================= Verified pages ================= */
    const DAYS_LEFT = (v) => Math.ceil((v.at + v.days * 864e5 - Date.now()) / 864e5);
    const verifyState = (p) => { const v = p.verify; if (!v || !v.at) return null; const left = DAYS_LEFT(v); return { v, left, state: left < 0 ? 'expired' : left <= 14 ? 'soon' : 'ok' }; };
    function verifyDialog(p, redraw) {
        let days = 90; const sel = h('select', { class: 'sel', 'aria-label': 'How long' }, [[30, '30 days'], [90, '3 months'], [180, '6 months'], [365, 'A year'], [3650, 'No expiry (10 years)']].map(([v, t]) => h('option', { value: v, text: t, selected: v === days })));
        UI.modal('Verify this page', h('div', {}, h('p', { class: 'mtext', text: 'Say that you checked this page and it is right. After the time you pick, it shows as out of date so someone checks it again.' }), sel), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Verify', onclick: () => { FB.updatePage(p.id, { verify: { by: me(), at: Date.now(), days: +sel.value } }); close(); UI.toast('Page verified.'); redraw(); } })] });
    }
    UI.verifyBar = function (p, redraw) {
        const s = verifyState(p); if (!s) return null;
        const when = new Date(s.v.at); const nice = MON[when.getMonth()] + ' ' + when.getDate() + ', ' + when.getFullYear();
        const msg = s.state === 'expired' ? 'Out of date: verified by ' + s.v.by.n + ' on ' + nice + ', ' + (-s.left) + ' day' + (-s.left === 1 ? '' : 's') + ' ago.' : 'Verified by ' + s.v.by.n + ' on ' + nice + (s.v.days >= 3650 ? '.' : ', good for ' + Math.max(0, s.left) + ' more day' + (s.left === 1 ? '' : 's') + '.');
        return h('div', { class: 'verbar ' + s.state }, ico(s.state === 'expired' ? 'clock' : 'badge-check'), h('span', { text: msg }), h('span', { class: 'grow' }), ro() ? null : h('button', { class: 'btn sm', onclick: () => verifyDialog(p, redraw) }, s.state === 'ok' ? 'Verify again' : 'Verify now'));
    };
    function verifiedView() {
        const el = h('div', { class: 'screen' }, h('h1', { class: 'h1', text: 'Verified pages' }));
        const all = allPages().filter((p) => !p.trashed && verifyState(p)).map((p) => Object.assign({ p }, verifyState(p)));
        if (!all.length) { el.append(h('p', { class: 'muted', text: 'No page is verified yet. Open a page, press the ... menu and pick Verify this page. Wikis stay trustworthy when someone says "I checked this".' })); return el; }
        const groups = [['expired', 'Out of date', 'Check these again'], ['soon', 'Expiring soon', 'Within 14 days'], ['ok', 'Verified', 'Good for now']];
        for (const [k, name, sub] of groups) {
            const l = all.filter((x) => x.state === k).sort((a, b) => a.left - b.left); if (!l.length) continue;
            el.append(h('h3', { class: 'verh', text: name + ' (' + l.length + ')' }), h('p', { class: 'muted sm', text: sub }), h('div', { class: 'verlist' }, l.map((x) => h('div', { class: 'verrow ' + k }, h('a', { href: '#/p/' + x.p.id }, UI.pageIcon(x.p), h('span', { text: x.p.title })), h('span', { class: 'muted sm', text: x.v.by.n + ', ' + (x.left < 0 ? (-x.left) + ' days late' : x.left + ' days left') }), ro() ? null : h('button', { class: 'btn sm', onclick: () => { FB.updatePage(x.p.id, { verify: { by: me(), at: Date.now(), days: x.v.days } }); FB.show(); } }, 'Verify again')))));
        }
        return el;
    }
    UI.verifyCount = () => allPages().filter((p) => { const s = !p.trashed && verifyState(p); return s && s.state !== 'ok'; }).length;

    /* ================= Open checkboxes -> Tasks ================= */
    const OPEN = /^(\s*)[-*] \[ \] (.+?)\s*$/;
    async function sendChecks(p, redraw) {
        const lines = String(p.body || '').split('\n'); let n = 0; const out = [];
        for (const ln of lines) { const m = OPEN.exec(ln); if (!m || /\(in Tasks\)$/.test(m[2]) || !m[2].trim()) { out.push(ln); continue; } const r = await FB.tools.run('create_task', { title: m[2].replace(/\s+/g, ' ').slice(0, 200), notes: 'From the page "' + p.title + '".' }); if (r && r.error) { out.push(ln); continue; } n++; out.push(m[1] + '- [ ] ' + m[2] + ' (in Tasks)'); }
        if (!n) { UI.toast('There are no open checkboxes to send.'); return; }
        FB.updatePage(p.id, { body: out.join('\n') }); UI.toast(n + ' task' + (n === 1 ? '' : 's') + ' added to Tasks.'); redraw();
    }

    // the ... menu
    const oldMenu = UI.extraPageMenu;
    UI.extraPageMenu = function (p, redraw) {
        const items = oldMenu ? oldMenu(p, redraw) : []; const mine = [];
        if (!ro() && (p.type === 'page' || p.type === 'database')) mine.push({ label: verifyState(p) ? 'Verify again' : 'Verify this page', icon: 'badge-check', onclick: () => verifyDialog(p, redraw) });
        if (!ro() && verifyState(p)) mine.push({ label: 'Remove verification', icon: 'x', onclick: () => { FB.updatePage(p.id, { verify: null }); redraw(); } });
        if (!ro() && p.type === 'page' && !p.locked && OPEN.test((String(p.body || '').split('\n').find((l) => OPEN.test(l) && !/\(in Tasks\)\s*$/.test(l))) || '')) mine.push({ label: 'Send open checkboxes to Tasks', icon: 'list-checks', onclick: () => sendChecks(p, redraw) });
        return items.concat(mine);
    };

    /* ================= Habits (kept in this browser) ================= */
    const KEY = 'flowbin_habits_v1';
    const load = () => { try { const x = JSON.parse(localStorage.getItem(KEY) || '{}'); return Array.isArray(x.habits) ? x : { habits: [] }; } catch (e) { return { habits: [] }; } };
    const save = (d) => { try { localStorage.setItem(KEY, JSON.stringify(d)); } catch (e) { UI.toast('Could not save your habits.', { bad: true }); } };
    const uid = () => 'h' + Math.random().toString(36).slice(2, 9);
    const HICONS = ['flame', 'heart', 'book', 'sun', 'check', 'star', 'bell', 'clock', 'pencil', 'zap'];
    const COLORS = ['#6fd42f', '#ff8a1f', '#22d3ee', '#3d8bff', '#e855f5', '#fdd835'];
    const weekStart = (d) => addDays(d, -((d.getDay() + 6) % 7));   // weeks start on Monday
    function streaks(hb) {
        const log = hb.log || {}; const t = new Date(); let cur = 0, d = log[iso(t)] ? t : addDays(t, -1);
        while (log[iso(d)]) { cur++; d = addDays(d, -1); }
        const days = Object.keys(log).filter((k) => log[k]).sort(); let best = 0, run = 0, prev = null;
        for (const k of days) { const dd = fromIso(k); run = prev && iso(addDays(prev, 1)) === k ? run + 1 : 1; if (run > best) best = run; prev = dd; }
        return { cur, best };
    }
    function habitsView() {
        let wk = weekStart(new Date()); const el = h('div', { class: 'screen habits' }); const data = () => load();
        const draw = () => {
            const d = data(), hs = d.habits.filter((x) => !x.archived), t = iso(new Date()); el.innerHTML = '';
            const days = Array.from({ length: 7 }, (_, i) => addDays(wk, i));
            const doneToday = hs.filter((x) => (x.log || {})[t]).length;
            const best = hs.reduce((m, x) => Math.max(m, streaks(x).cur), 0);
            let cells = 0, hit = 0; for (const x of hs) for (let i = 0; i < 30; i++) { const k = iso(addDays(new Date(), -i)); if (k >= iso(new Date(x.created || Date.now()))) { cells++; if ((x.log || {})[k]) hit++; } }
            el.append(h('div', { class: 'hhead' }, h('h1', { class: 'h1', text: 'Habits' }), h('span', { class: 'grow' }), h('button', { class: 'btn pri sm', onclick: addHabit }, ico('plus'), 'New habit')));
            el.append(h('div', { class: 'hsum' }, [[doneToday + ' of ' + hs.length, 'done today'], [best + ' day' + (best === 1 ? '' : 's'), 'longest streak running'], [(cells ? Math.round(hit / cells * 100) : 0) + '%', 'of the last 30 days']].map(([a, b]) => h('div', { class: 'hcard' }, h('b', { text: a }), h('span', { class: 'muted sm', text: b })))));
            if (!hs.length) { el.append(h('p', { class: 'muted', text: 'Habits are small things you want to do again and again, like reading or a walk. Add one and tick it each day. They are saved in this browser only.' })); return; }
            el.append(h('div', { class: 'hnav' }, h('button', { class: 'btn sm', onclick: () => { wk = addDays(wk, -7); draw(); } }, ico('arrow-left')), h('b', { text: MON[days[0].getMonth()] + ' ' + days[0].getDate() + ' to ' + MON[days[6].getMonth()] + ' ' + days[6].getDate() }), h('button', { class: 'btn sm', onclick: () => { wk = addDays(wk, 7); draw(); } }, ico('arrow-right')), iso(wk) !== iso(weekStart(new Date())) ? h('button', { class: 'btn sm', onclick: () => { wk = weekStart(new Date()); draw(); } }, 'This week') : null));
            const grid = h('div', { class: 'hgrid' }); grid.append(h('span'), ...days.map((x) => h('span', { class: 'hday' + (iso(x) === t ? ' today' : ''), text: WD[x.getDay()].slice(0, 3) + ' ' + x.getDate() })), h('span', { class: 'hday', text: 'Week' }), h('span', { class: 'hday', text: 'Streak' }));
            for (const hb of hs) {
                const log = hb.log || {}; const n = days.filter((x) => log[iso(x)]).length; const s = streaks(hb);
                grid.append(h('button', { class: 'hname', style: '--hc:' + hb.color, title: 'Edit this habit', onclick: (e) => UI.menu(e.currentTarget, [{ label: 'Rename', icon: 'pencil', onclick: async () => { const v = await UI.ask('Rename habit', 'Name', hb.name); if (v && v.trim()) { hb.name = v.trim().slice(0, 60); save(d); draw(); } } }, { label: 'Times a week: ' + hb.target + ' (change)', icon: 'repeat', onclick: async () => { const v = await UI.ask('Goal per week', 'Times a week (1 to 7)', String(hb.target)); const k = Math.round(Number(v)); if (k >= 1 && k <= 7) { hb.target = k; save(d); draw(); } } }, { label: 'Archive', icon: 'folder', onclick: () => { hb.archived = true; save(d); draw(); } }, { label: 'Delete', icon: 'trash', danger: true, onclick: async () => { if (await UI.confirm('Delete this habit?', 'Its whole history goes too.', 'Delete', true)) { d.habits = d.habits.filter((x) => x.id !== hb.id); save(d); draw(); } } }]) }, ico(hb.icon), h('span', { text: hb.name })));
                for (const x of days) { const k = iso(x), on = !!log[k], fut = k > t; grid.append(h('button', { class: 'hbox' + (on ? ' on' : '') + (k === t ? ' today' : ''), style: '--hc:' + hb.color, disabled: fut, 'aria-pressed': String(on), 'aria-label': hb.name + ' on ' + k, onclick: () => { hb.log = hb.log || {}; if (on) delete hb.log[k]; else hb.log[k] = 1; save(d); draw(); } }, on ? ico('check') : null)); }
                grid.append(h('span', { class: 'hwk' + (n >= hb.target ? ' hit' : ''), text: n + '/' + hb.target }), h('span', { class: 'hstreak', title: 'Best: ' + s.best }, ico('flame'), String(s.cur)));
            }
            el.append(grid);
            // the last 8 weeks as little squares
            el.append(h('h3', { class: 'verh', text: 'Last 8 weeks' }));
            const heat = h('div', { class: 'hheat' }); const start = addDays(weekStart(new Date()), -49);
            for (const hb of hs) heat.append(h('div', { class: 'hrow' }, h('span', { class: 'hlab', text: hb.name }), h('div', { class: 'hsq' }, Array.from({ length: 56 }, (_, i) => { const x = addDays(start, i), k = iso(x); return h('i', { class: (hb.log || {})[k] ? 'on' : k > t ? 'fut' : '', style: '--hc:' + hb.color, title: k }); }))));
            el.append(heat);
            const arch = d.habits.filter((x) => x.archived); if (arch.length) el.append(h('p', { class: 'muted sm' }, arch.length + ' archived: ', arch.map((x) => h('button', { class: 'linkbtn', text: x.name + ' (bring back)', onclick: () => { x.archived = false; save(d); draw(); } }))));
        };
        function addHabit() {
            const d = data(); const inp = h('input', { class: 'inp', placeholder: 'For example: Read 20 minutes', 'aria-label': 'Habit name' }); let ic = HICONS[0], col = COLORS[0], tg = 5;
            const icons = h('div', { class: 'hpick' }), cols = h('div', { class: 'hpick' });
            const paint = () => { icons.innerHTML = ''; cols.innerHTML = ''; HICONS.forEach((n) => icons.append(h('button', { class: 'hp' + (n === ic ? ' on' : ''), 'aria-label': n, onclick: () => { ic = n; paint(); } }, ico(n)))); COLORS.forEach((c) => cols.append(h('button', { class: 'hp sw' + (c === col ? ' on' : ''), style: 'background:' + c, 'aria-label': c, onclick: () => { col = c; paint(); } }))); };
            paint(); const tgs = h('select', { class: 'sel', 'aria-label': 'Times a week' }, [1, 2, 3, 4, 5, 6, 7].map((v) => h('option', { value: v, text: v + ' time' + (v === 1 ? '' : 's') + ' a week', selected: v === tg })));
            const add = (close) => { const n = inp.value.trim(); if (!n) { inp.focus(); return; } d.habits.push({ id: uid(), name: n.slice(0, 60), icon: ic, color: col, target: +tgs.value, created: Date.now(), log: {} }); save(d); close(); draw(); };
            UI.modal('New habit', h('div', { class: 'hform' }, inp, h('label', { class: 'muted sm', text: 'Goal' }), tgs, h('label', { class: 'muted sm', text: 'Icon' }), icons, h('label', { class: 'muted sm', text: 'Color' }), cols), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Add', onclick: () => add(close) })] });
        }
        draw(); return el;
    }

    UI.moreNav = function (navBtn) {
        return [h('button', { class: 'nav', onclick: () => UI.openToday() }, ico('sun'), h('span', { text: 'Today' })), navBtn('flame', 'Habits', '#/habits', 'habits'), navBtn('badge-check', 'Verified', '#/verified', 'verified', UI.verifyCount() ? h('small', { class: 'badge', text: String(UI.verifyCount()) }) : null)];
    };
    UI.extraRoutes = Object.assign(UI.extraRoutes || {}, { habits: habitsView, verified: verifiedView });
    UI.extraTitles = Object.assign(UI.extraTitles || {}, { habits: 'Habits', verified: 'Verified pages' });
})(typeof window !== 'undefined' ? window : globalThis);
