/* Flowbin teamwork (Unlicense / CC0): teams (a name for a group of people you can @mention or give tasks to), review requests with approvals on a page,
   a Reviews screen, and reactions on comments. Teams live in the workspace settings and reviews live on the page, so they sync like everything else.
   Answers to a review are comments, so even people who may only comment can approve or ask for changes. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; if (!FB || !FB.ui) return;
    const UI = FB.ui, h = UI.h, ico = UI.ico, C = () => FB.cloud;
    const slugOf = (s) => String(s || '').toLowerCase().replace(/[^a-z0-9._-]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 30);
    const cloud = () => C() && C().mode === 'cloud';
    const myUser = () => { const u = (C() && C().user) || {}; return { username: String(u.username || '').toLowerCase(), display: u.display || u.username || 'You' }; };
    const teams = () => FB.settings().teams || [];
    const myTeams = () => { const u = myUser().username; return teams().filter((t) => (t.members || []).map((m) => String(m).toLowerCase()).includes(u)); };
    const TEAM_COLORS = ['#38bdf8', '#a78bfa', '#f472b6', '#fb923c', '#facc15', '#4ade80', '#2dd4bf', '#94a3b8'];
    UI.myTeamNames = () => myTeams().map((t) => t.name.toLowerCase());
    const canEdit = () => !!C() && !C().readOnly();

    // ---------- teams ----------
    UI.teamsCard = function (redraw) {
        const c = C(), owner = c.role === 'owner', list = teams(), people = c.members.people;
        const card = h('section', { class: 'card tw-teams' }, h('h3', { text: 'Teams' }),
            h('p', { class: 'muted sm', text: 'A team is a named group of people. Type @team-name in a comment to tell everyone in it, or put the team name in a task\'s Assignee column to give it to the whole team.' }));
        const save = (next) => { FB.setSetting('teams', next); redraw(); };
        if (!list.length) card.append(h('p', { class: 'muted sm', text: 'No teams yet.' }));
        for (const t of list) {
            const row = h('div', { class: 'tw-team' }, h('span', { class: 'tw-dot', style: 'background:' + (t.color || TEAM_COLORS[0]) }),
                h('span', { class: 'pn' }, h('b', { text: t.name }), h('small', { text: '@' + (t.slug || slugOf(t.name)) + ' · ' + (t.members || []).length + ' member' + ((t.members || []).length === 1 ? '' : 's') })));
            const mem = h('div', { class: 'tw-members' });
            for (const u of t.members || []) {
                const p = people.find((x) => String(x.username).toLowerCase() === String(u).toLowerCase());
                mem.append(h('span', { class: 'tw-chip' }, UI.avatar(p ? p.display : u, { sm: true }), p ? p.display : u,
                    owner ? h('button', { class: 'tw-x', title: 'Remove from the team', 'aria-label': 'Remove ' + u, onclick: () => save(teams().map((x) => x.id === t.id ? Object.assign({}, x, { members: (x.members || []).filter((m) => m !== u) }) : x)) }, ico('x')) : null));
            }
            if (owner) {
                const free = people.filter((p) => !(t.members || []).map((m) => String(m).toLowerCase()).includes(String(p.username).toLowerCase()));
                if (free.length) mem.append(h('select', { class: 'sel sm', 'aria-label': 'Add someone to ' + t.name, onchange: (e) => { const v = e.target.value; if (!v) return; save(teams().map((x) => x.id === t.id ? Object.assign({}, x, { members: (x.members || []).concat([v]) }) : x)); } }, [h('option', { value: '', text: 'Add a person...' })].concat(free.map((p) => h('option', { value: p.username, text: p.display })))));
                mem.append(h('button', { class: 'ibtn', title: 'Delete team', 'aria-label': 'Delete ' + t.name, onclick: async () => { if (await UI.confirm('Delete the team "' + t.name + '"?', 'The people stay in the workspace. Only the team goes away.', 'Delete team', true)) save(teams().filter((x) => x.id !== t.id)); } }, ico('trash')));
            }
            card.append(row, mem);
        }
        if (owner) {
            const nm = h('input', { class: 'inp sm', placeholder: 'New team, for example Design', 'aria-label': 'New team name', maxlength: 30 });
            const add = () => { const name = nm.value.trim(); if (!name) return; const slug = slugOf(name); if (!slug) { UI.toast('Use letters or numbers in the name.', { bad: true }); return; } if (teams().some((t) => (t.slug || slugOf(t.name)) === slug) || people.some((p) => slugOf(p.username) === slug)) { UI.toast('That name is already taken by a team or a person.', { bad: true }); return; } save(teams().concat([{ id: FB.uid('t'), name, slug, color: TEAM_COLORS[teams().length % TEAM_COLORS.length], members: [] }])); };
            nm.addEventListener('keydown', (e) => { if (e.key === 'Enter') add(); });
            card.append(h('div', { class: 'row gap wrap addp' }, nm, h('button', { class: 'btn sm', onclick: add }, ico('plus'), 'Create team')));
        } else if (list.length) card.append(h('p', { class: 'muted sm', text: 'Only the owner can change teams.' }));
        return card;
    };

    // ---------- reactions on comments ----------
    const REACT = [['heart', 'Love it'], ['check', 'Agree'], ['star', 'Great'], ['lightbulb', 'Good idea'], ['rocket', 'Ship it']];
    UI.reactBar = function (cm) {
        const me = myUser().display, can = !C() || C().canComment ? (!C() || C().canComment()) : true, rs = cm.reactions || {};
        const bar = h('div', { class: 'tw-reacts' });
        for (const [name, tip] of REACT) {
            const who = rs[name] || [], mine = who.includes(me);
            if (!who.length && !can) continue;
            bar.append(h('button', { class: 'tw-react' + (mine ? ' on' : '') + (who.length ? '' : ' empty'), title: tip + (who.length ? ' · ' + who.join(', ') : ''), 'aria-label': tip + ', ' + who.length, 'aria-pressed': mine ? 'true' : 'false', disabled: !can || null,
                onclick: () => { const next = Object.assign({}, cm.reactions || {}); const l = (next[name] || []).filter((x) => x !== me); if (!mine) l.push(me); if (l.length) next[name] = l; else delete next[name]; FB.setComment(cm.id, { reactions: next }); } }, ico(name), who.length ? h('small', { text: String(who.length) }) : null));
        }
        return bar;
    };

    // ---------- reviews ----------
    const people = () => (C() && C().members && C().members.people) || [];
    const decisionsOf = (p) => { const rv = p.review; if (!rv) return []; const latest = new Map(); for (const c of FB.commentsOf(p.id)) if (c.review && c.review.id === rv.id) latest.set(c.review.u || c.by.n, { u: c.review.u || '', n: c.by.n, st: c.review.st, at: c.at, text: c.text }); return [...latest.values()]; };
    const teamHas = (slug, u) => { const t = teams().find((x) => (x.slug || slugOf(x.name)) === slug); return !!t && (t.members || []).map((m) => String(m).toLowerCase()).includes(u); };
    const isReviewer = (rv, u) => (rv.reviewers || []).some((r) => r.t === 'team' ? teamHas(r.s, u) : String(r.s).toLowerCase() === u);
    function statusOf(p) {
        const rv = p.review; if (!rv) return null; const ds = decisionsOf(p);
        if (ds.some((d) => d.st === 'changes')) return 'changes';
        const ok = (rv.reviewers || []).length && (rv.reviewers || []).every((r) => ds.some((d) => d.st === 'approved' && (r.t === 'team' ? teamHas(r.s, String(d.u).toLowerCase()) : String(r.s).toLowerCase() === String(d.u).toLowerCase())));
        return ok ? 'approved' : 'requested';
    }
    const LABEL = { requested: ['Waiting for review', 'c-yellow'], approved: ['Approved', 'c-green'], changes: ['Changes requested', 'c-red'] };
    const reviewsToDo = () => { if (!cloud()) return []; const u = myUser().username; return Object.values(FB.pages()).filter((p) => !p.trashed && p.review && isReviewer(p.review, u) && !decisionsOf(p).some((d) => String(d.u).toLowerCase() === u) && statusOf(p) !== 'approved' || false).filter((p) => p.review); };
    UI.reviewCount = () => { try { return reviewsToDo().length; } catch (e) { return 0; } };

    function requestDialog(p, done) {
        const me = myUser(); const picked = new Set(((p.review && p.review.reviewers) || []).map((r) => r.t + ':' + r.s));
        const note = h('textarea', { class: 'inp', rows: 3, placeholder: 'What should they look at? (optional)', 'aria-label': 'Note for the reviewers', maxlength: 500 });
        const box = h('div', { class: 'tw-pick' });
        for (const t of teams()) { const k = 'team:' + (t.slug || slugOf(t.name)); box.append(h('label', { class: 'tw-opt' }, h('input', { type: 'checkbox', checked: picked.has(k) || null, onchange: (e) => { e.target.checked ? picked.add(k) : picked.delete(k); } }), h('span', { class: 'tw-dot', style: 'background:' + (t.color || TEAM_COLORS[0]) }), t.name, h('small', { class: 'muted', text: ' team' }))); }
        for (const x of people()) { if (String(x.username).toLowerCase() === me.username) continue; const k = 'user:' + String(x.username).toLowerCase(); box.append(h('label', { class: 'tw-opt' }, h('input', { type: 'checkbox', checked: picked.has(k) || null, onchange: (e) => { e.target.checked ? picked.add(k) : picked.delete(k); } }), UI.avatar(x.display, { sm: true }), x.display, h('small', { class: 'muted', text: ' @' + x.username }))); }
        if (!box.children.length) box.append(h('p', { class: 'muted sm', text: 'Invite people to this workspace first, then ask them to review.' }));
        UI.modal('Ask for a review', h('div', { class: 'form' }, h('p', { class: 'mtext', text: 'Pick who should look at "' + p.title + '". They get a message in their inbox, and the page shows who has approved.' }), box, note), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Ask for review', onclick: () => {
            const reviewers = [...picked].map((k) => { const [t, s] = [k.slice(0, k.indexOf(':')), k.slice(k.indexOf(':') + 1)]; const nm = t === 'team' ? ((teams().find((x) => (x.slug || slugOf(x.name)) === s) || {}).name || s) : ((people().find((x) => String(x.username).toLowerCase() === s) || {}).display || s); return { t, s, n: nm }; });
            if (!reviewers.length) { UI.toast('Pick at least one reviewer.', { bad: true }); return; }
            const at = Date.now(); FB.updatePage(p.id, { review: { id: FB.uid('rv'), by: { n: me.display, u: me.username }, reviewers, note: note.value.trim(), at, event: { kind: 'requested', at, note: note.value.trim() } } });
            close(); UI.toast('Review requested.'); done && done(); } })] });
    }
    function answer(p, st, done) {
        const note = h('textarea', { class: 'inp', rows: 3, placeholder: st === 'approved' ? 'Anything to add? (optional)' : 'What needs to change?', 'aria-label': 'Your note', maxlength: 500 });
        UI.modal(st === 'approved' ? 'Approve this page' : 'Ask for changes', h('div', { class: 'form' }, note), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: st === 'approved' ? 'Approve' : 'Ask for changes', onclick: () => {
            const me = myUser(), rv = p.review; if (st !== 'approved' && !note.value.trim()) { UI.toast('Say what needs to change.', { bad: true }); return; }
            const text = (st === 'approved' ? 'Approved this page' : 'Asked for changes') + (note.value.trim() ? ': ' + note.value.trim() : '');
            try { const cm = FB.addComment({ page: p.id, text, by: { k: 'user', n: me.display } }); FB.setComment(cm.id, { review: { id: rv.id, st, u: me.username, to: (rv.by && rv.by.u) || '' } }); } catch (e) { UI.toast(e.message, { bad: true }); return; }
            close(); UI.toast(st === 'approved' ? 'Approved.' : 'Changes requested.'); done && done(); } })] });
    }
    UI.reviewButton = function (p, redraw) {
        if (!cloud() || p.trashed || !canEdit()) return null;
        const active = !!p.review;
        return h('button', { class: 'ibtn', title: active ? 'Review: ' + (LABEL[statusOf(p)] || [''])[0] : 'Ask for a review', 'aria-label': 'Ask for a review', onclick: () => requestDialog(p, redraw) }, ico('list-checks'));
    };
    // the bar redraws itself when answers arrive (they are comments, possibly from someone else)
    UI.reviewBar = function (p, redraw) {
        const wrap = h('div', { class: 'tw-rwrap' }), build = () => { const cur = FB.get(p.id); wrap.textContent = ''; if (cur && cur.review) wrap.append(reviewBarOf(cur, () => { build(); redraw && redraw(); })); };
        build(); const off = FB.subscribe((k) => { if (!wrap.isConnected) { if (wrap._s) off(); return; } wrap._s = true; if (k === 'comment' || k === 'page-edit' || k === 'settings' || k === 'remote') { clearTimeout(wrap._t); wrap._t = setTimeout(() => { if (wrap.isConnected) build(); }, 120); } });
        return wrap;
    };
    function reviewBarOf(p, redraw) {
        const rv = p.review, st = statusOf(p), me = myUser(), ds = decisionsOf(p), lab = LABEL[st];
        const bar = h('section', { class: 'tw-review st-' + st }, h('div', { class: 'tw-rh' }, ico('list-checks'), h('b', { text: 'Review' }), h('span', { class: 'tagc ' + lab[1], text: lab[0] }), h('span', { class: 'grow' }),
            rv.by ? h('small', { class: 'muted', text: 'asked by ' + rv.by.n + ' ' + UI.ago(rv.at) }) : null));
        if (rv.note) bar.append(h('p', { class: 'tw-note', text: rv.note }));
        const who = h('div', { class: 'tw-who' });
        for (const r of rv.reviewers || []) {
            const d = ds.find((x) => r.t === 'team' ? teamHas(r.s, String(x.u).toLowerCase()) : String(x.u).toLowerCase() === String(r.s).toLowerCase());
            who.append(h('span', { class: 'tw-chip st-' + (d ? d.st : 'wait'), title: d ? (d.n + ': ' + d.text) : 'Has not answered yet' }, r.t === 'team' ? h('span', { class: 'tw-dot', style: 'background:' + ((teams().find((x) => (x.slug || slugOf(x.name)) === r.s) || {}).color || TEAM_COLORS[0]) }) : UI.avatar(r.n, { sm: true }), r.n, d ? ico(d.st === 'approved' ? 'check' : 'x') : h('small', { class: 'muted', text: ' waiting' })));
        }
        bar.append(who);
        if (st === 'approved' && p.updated - (rv.at || 0) > 0 && ds.length && p.updated > Math.max.apply(null, ds.map((d) => d.at)) + 15000) bar.append(h('p', { class: 'tw-warn', text: 'This page was edited after it was approved.' }));
        const acts = h('div', { class: 'row gap wrap' });
        const reviewer = isReviewer(rv, me.username) && C().canComment && C().canComment();
        if (reviewer) { acts.append(h('button', { class: 'btn sm pri', onclick: () => answer(p, 'approved', redraw) }, ico('check'), 'Approve'), h('button', { class: 'btn sm', onclick: () => answer(p, 'changes', redraw) }, ico('x'), 'Ask for changes')); }
        if (canEdit() && (me.username === String((rv.by && rv.by.u) || '').toLowerCase() || C().role === 'owner')) {
            acts.append(h('button', { class: 'btn sm', onclick: () => requestDialog(p, redraw) }, 'Ask again'), h('button', { class: 'btn sm', onclick: () => { FB.updatePage(p.id, { review: null }); redraw && redraw(); } }, 'Close review'));
        }
        if (acts.children.length) bar.append(acts);
        return bar;
    }

    function reviewsView() {
        const el = h('div', { class: 'screen reviews' });
        const draw = () => {
            el.textContent = ''; const me = myUser();
            el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: 'Reviews' }), h('p', { class: 'muted', text: 'Pages people asked others to look at. Open a page to approve it or ask for changes.' }))));
            if (!cloud()) { el.append(h('p', { class: 'muted pad', text: 'Reviews are for shared workspaces. Sign in and open a shared workspace to ask teammates to review pages.' })); return; }
            const all = Object.values(FB.pages()).filter((p) => !p.trashed && p.review), todo = reviewsToDo(), mine = all.filter((p) => p.review.by && String(p.review.by.u).toLowerCase() === me.username);
            const rest = all.filter((p) => !todo.includes(p) && !mine.includes(p));
            const section = (title, list, empty) => { const s = h('section', { class: 'card' }, h('h3', { text: title + (list.length ? ' (' + list.length + ')' : '') })); if (!list.length) s.append(h('p', { class: 'muted sm', text: empty })); for (const p of list.sort((a, b) => (b.review.at || 0) - (a.review.at || 0))) { const st = statusOf(p), l = LABEL[st]; s.append(h('a', { class: 'prow tw-rrow', href: '#/p/' + p.id }, UI.pageIcon(p), h('span', { class: 'pn' }, h('b', { text: p.title }), h('small', { text: 'asked by ' + ((p.review.by && p.review.by.n) || '?') + ' · ' + UI.ago(p.review.at) + (p.review.note ? ' · ' + p.review.note : '') })), h('span', { class: 'tagc ' + l[1], text: l[0] }))); } return s; };
            el.append(section('Waiting for you', todo, 'Nothing is waiting for your review.'), section('You asked for these', mine, 'You have not asked anyone to review a page yet. Use the checklist button at the top of a page.'));
            if (rest.length) el.append(section('Other reviews in this workspace', rest, ''));
        };
        draw(); const off = FB.subscribe((k) => { if (!el.isConnected) { if (el._s) off(); return; } el._s = true; if (['page-edit', 'comment', 'settings', 'members', 'restore', 'remote'].includes(k)) { clearTimeout(el._t); el._t = setTimeout(() => { if (el.isConnected) draw(); }, 150); } });
        return el;
    }
    UI.extraRoutes = UI.extraRoutes || {}; UI.extraRoutes.reviews = reviewsView;
})(typeof window !== 'undefined' ? window : globalThis);
