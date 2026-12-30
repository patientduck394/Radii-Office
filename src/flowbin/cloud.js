/* Flowbin Cloud client (Unlicense / CC0): sign in, shared workspaces and live collaboration for people AND agents.
   A workspace is synced as small items (see entities.js): everyone's edits to different items just arrive, edits to the SAME item are merged
   field by field (and line by line in text), and every change says whether a person or an agent made it.
   On a site without the Flowbin Cloud server (like radii-office.com/flowbin/app) it quietly stays in local mode: no account, data in this browser. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico; const E = FB.entities;
    const C = FB.cloud = { mode: 'local', user: null, status: 'local', spaces: [], wid: '', role: 'owner', name: '', personal: true, members: { people: [], agents: [] }, presence: [], activity: [], unread: 0, tab: Math.random().toString(36).slice(2, 10), live: false };
    const own = new Map();   // key -> recent JSON this device pushed (its own echoes must never be merged back into the text: that duplicated lines)
    let meta = { seq: 0, items: {} }, metaKey = '', wsKey = '', base = new Map(), pushT = 0, pushing = false, again = false, pollT = 0, wsReady = false, sock = null, sockT = 0, pingT = 0, retry = 0, seenKey = '';
    const hashOf = (json) => E.hash(json == null ? 'null' : json);
    const saveMeta = () => { try { localStorage.setItem(metaKey, JSON.stringify(meta)); } catch (e) { /* fine */ } };
    const loadMeta = () => { try { meta = Object.assign({ seq: 0, items: {} }, JSON.parse(localStorage.getItem(metaKey) || '{}')); } catch (e) { meta = { seq: 0, items: {} }; } meta.items = meta.items || {}; };
    const readOnly = () => C.role === 'viewer' || C.role === 'commenter';
    const pushBlocked = () => C.role === 'viewer';   // a commenter still syncs, but only comments (the server checks too)

    async function api(path, method, body) {
        const res = await fetch(path, { method: method || 'GET', credentials: 'same-origin', headers: Object.assign({ 'x-requested-with': 'flowbin' }, body ? { 'content-type': 'application/json' } : {}), body: body ? JSON.stringify(body) : undefined });
        const text = await res.text(); let data = {}; try { data = JSON.parse(text); } catch (e) { /* not json */ }
        if (!res.ok) { const e = new Error(data.error || ('Error ' + res.status)); e.status = res.status; e.data = data; throw e; }
        return data;
    }
    C.api = api;
    const W = (p) => '/api/w/' + C.wid + p;

    // ---------- status pill ----------
    const LABEL = { synced: ['Synced', 'check'], saving: ['Saving...', 'upload'], offline: ['Offline: will sync later', 'alert-triangle'], conflict: ['Needs attention', 'alert-triangle'], error: ['Sync problem', 'alert-triangle'], toolarge: ['Too large to sync', 'alert-triangle'], local: ['Local only', 'folder'], viewonly: ['View only', 'eye'] };
    function setStatus(s) { C.status = s; for (const el of document.querySelectorAll('.syncpill')) paintPill(el); }
    function paintPill(el) { const l = LABEL[readOnly() && C.status === 'synced' ? 'viewonly' : C.status] || LABEL.local; el.className = 'syncpill s-' + C.status; el.textContent = ''; el.append(ico(l[1]), h('span', { text: l[0] })); if (C.live && C.mode === 'cloud') el.append(h('i', { class: 'livedot', title: 'Live: changes from other people and agents arrive instantly' })); el.title = C.mode === 'cloud' ? 'This workspace is kept in your Flowbin account and shared live. Click to sync now.' : 'Your workspace is stored in this browser only.'; }
    C.pill = () => { const el = h('button', { class: 'syncpill', onclick: () => { if (C.mode === 'cloud') C.syncNow(true); else UI.go('#/settings'); } }); paintPill(el); return el; };

    // ---------- starting ----------
    async function probe() {
        try { const r = await fetch('/api/me', { credentials: 'same-origin', headers: { accept: 'application/json' } }); if (!(r.headers.get('content-type') || '').includes('json')) return null; const d = await r.json(); return d && d.cloud ? d : null; }
        catch (e) { return null; }
    }
    C.start = async function () {
        const me = await probe();
        if (!me) { C.mode = 'local'; setStatus('local'); return; }
        C.mode = 'cloud'; const qs = new URLSearchParams(location.search); const joinCode = qs.get('join');
        let user = me.user;
        if (!user) user = await gate(false, joinCode);
        C.user = user; seenKeyFor(user);
        let wid = qs.get('w') || '';
        if (joinCode) { try { const r = await api('/api/join', 'POST', { code: joinCode }); wid = r.id; UI.toast('You joined the workspace.'); } catch (e) { UI.toast(e.message, { bad: true, ms: 6000 }); } history.replaceState(null, '', location.pathname + location.hash); }
        try { C.spaces = (await api('/api/workspaces')).workspaces; } catch (e) { if (e.status === 401) { C.user = null; return C.start(); } C.spaces = []; }
        const last = (() => { try { return localStorage.getItem('flowbin_last_u' + user.id); } catch (e) { return ''; } })();
        const pick = C.spaces.find((x) => x.id === wid) || C.spaces.find((x) => x.id === last) || C.spaces[0];
        if (!pick) { UI.toast('Could not find your workspace.', { bad: true }); C.mode = 'local'; return; }
        await openSpace(pick);
    };
    const seenKeyFor = (u) => { seenKey = 'flowbin_seen_u' + u.id; };
    async function openSpace(sp) {
        C.wid = sp.id; C.role = sp.role; C.name = sp.name; C.personal = !!sp.personal; wsKey = 'flowbin_ws_' + sp.id; metaKey = 'flowbin_sync_' + sp.id;
        try { localStorage.setItem('flowbin_last_u' + C.user.id, sp.id); } catch (e) { /* fine */ }
        FB.useStorageKey(wsKey); loadMeta(); base = new Map();
        const have = !!localStorage.getItem(wsKey);
        let res = null;
        try { res = await api(W('/pull?since=' + (have ? meta.seq : 0))); } catch (e) { if (e.status === 401) { C.user = null; return C.start(); } if (e.status === 403) { UI.toast('You no longer have access to that workspace.', { bad: true }); try { localStorage.removeItem('flowbin_last_u' + C.user.id); } catch (e2) { /* fine */ } const other = C.spaces.find((x) => x.id !== sp.id); if (other) return openSpace(other); } setStatus('offline'); }
        let wsObj = null; try { wsObj = have ? JSON.parse(localStorage.getItem(wsKey)) : null; } catch (e) { wsObj = null; }
        if (res) {
            C.role = res.role; C.name = res.name; C.members = res.members;
            if (!wsObj) { wsObj = E.implode(res.entities.map((x) => ({ key: x.key, kind: x.kind, data: x.data }))); meta = { seq: 0, items: {} }; for (const x of res.entities) { meta.items[x.key] = { v: x.version, h: hashOf(x.data == null ? null : E.stable(x.data)) }; if (x.data != null) base.set(x.key, E.stable(x.data)); } }
            else restoreBases(wsObj), reconcile(wsObj, res.entities, true);
            meta.seq = res.seq;
            if (!res.entities.length && res.seq === 0 && !have) {   // a brand new workspace: it starts with the welcome pages and tasks
                const anon = C.personal ? localStorage.getItem('flowbin_workspace_v1') : null; if (anon) { try { wsObj = JSON.parse(anon); } catch (e) { /* seed below */ } }
            }
        } else if (wsObj) restoreBases(wsObj);
        if (wsObj) { wsObj.comments = wsObj.comments || {}; try { localStorage.setItem(wsKey, JSON.stringify(wsObj)); } catch (e) { /* quota */ } }
        saveMeta();
    }
    // the last-known server version of items that did not change on this device is what we can merge against later
    function restoreBases(wsObj) { const local = E.explode(wsObj); for (const [k, v] of local) { const m = meta.items[k]; if (m && hashOf(v.json) === m.h) base.set(k, v.json); } }

    // called by app.js after the workspace is loaded
    C.ready = function () {
        wsReady = true; if (C.mode !== 'cloud') return;
        document.body.classList.toggle('readonly', readOnly());
        setStatus('synced'); schedule(400); loadActivity(); connect();
        pollT = setInterval(() => { if (!C.live) pull(); }, 45000);
        document.addEventListener('visibilitychange', () => { if (!document.hidden) { if (!C.live) connect(); pull(); } });
        root.addEventListener('online', () => { connect(); schedule(300); pull(); });
    };

    // ---------- reconciling: other people's items arrive, merged with what is changed here ----------
    function reconcile(ws, entities, quiet) {
        const local = E.explode(ws); const changed = []; let touched = false;
        for (const e of entities) {
            const key = e.key, kind = e.kind; const theirs = e.data == null ? null : E.stable(e.data); const m = meta.items[key]; const lj = local.has(key) ? local.get(key).json : null;
            const mine = m ? (hashOf(lj) !== m.h && !(lj == null && m.h === hashOf(null))) : (lj != null);   // changed here since the last time it matched the server
            if (m && m.v === e.version && !mine) continue;
            if (m && e.version < m.v) continue;   // older than what is already here
            if (theirs != null && own.has(key) && own.get(key).has(theirs)) continue;   // an echo of something this device pushed itself
            if (!mine) { if (lj !== theirs) { E.applyOne(ws, key, kind, e.data); changed.push({ key, kind, deleted: e.data == null }); } }
            else {
                const baseJ = base.get(key); const merged = E.mergeItem(kind, baseJ ? JSON.parse(baseJ) : null, lj ? JSON.parse(lj) : null, e.data);
                const mj = merged == null ? null : E.stable(merged);
                if (mj !== lj) { E.applyOne(ws, key, kind, merged); changed.push({ key, kind, deleted: merged == null }); }
            }
            meta.items[key] = { v: e.version, h: hashOf(theirs) }; if (theirs != null) base.set(key, theirs); else base.delete(key); touched = true;
        }
        if (touched) saveMeta();
        if (!quiet && changed.length) { try { localStorage.setItem(wsKey, JSON.stringify(ws)); } catch (e) { /* quota */ } announce(changed); }
        return changed;
    }
    function announce(changed) {
        const dbs = new Set();
        for (const c of changed) {
            const id = c.key.split(':')[1];
            if (c.kind === 'p') { if (c.deleted) FB.emit('page-delete', id); else FB.emit('page-edit', id); FB.emit('page-new', id); FB.emit('remote-page', id); }
            else if (c.kind === 'r') dbs.add(id);
            else if (c.kind === 's') FB.emit('settings'); else if (c.kind === 'f') FB.emit('file', id); else if (c.kind === 'w') FB.emit('workflow', id); else if (c.kind === 'c') FB.emit('comment', (FB.ws().comments[id] || {}).page);
            else if (c.kind === 'm') FB.emit('msg', (FB.ws().messages[id] || c.page || {}).page || c.page); else if (c.kind === 'o') FB.emit('shape', (FB.ws().shapes[id] || {}).page || c.page);
        }
        for (const d of dbs) FB.emit('db-rows', d);
    }
    function pendingOps() {
        const ws = FB.ws(); const local = E.explode(ws); const ops = [];
        for (const [key, v] of local) { const m = meta.items[key]; if (!m) ops.push({ key, kind: v.kind, data: JSON.parse(v.json), base: 0, _h: hashOf(v.json), _j: v.json }); else if (hashOf(v.json) !== m.h) ops.push({ key, kind: v.kind, data: JSON.parse(v.json), base: m.v, _h: hashOf(v.json), _j: v.json }); }
        for (const [key, m] of Object.entries(meta.items)) if (m.h !== hashOf(null) && !local.has(key)) ops.push({ key, kind: key[0], data: null, base: m.v, _h: hashOf(null), _j: null });
        return ops;
    }

    // ---------- pushing and pulling ----------
    C.fast = () => { if (C.mode === 'cloud' && wsReady && !pushBlocked()) schedule(120); };   // chat and drawing should reach others right away
    C.dirty = function () { if (C.mode !== 'cloud' || !wsReady || pushBlocked()) return; if (C.status !== 'conflict') setStatus('saving'); schedule(FB.actor ? 600 : 1200); };
    const schedule = (ms) => { clearTimeout(pushT); pushT = setTimeout(push, ms); };
    async function push() {
        if (C.mode !== 'cloud' || !C.user || pushBlocked()) return;
        if (pushing) { again = true; return; }
        pushing = true; again = false; FB.flush();
        try {
            for (let round = 0; round < 5; round++) {
                const ops = pendingOps().filter((o) => C.role !== 'commenter' || /^[cm]:/.test(o.key)); if (!ops.length) { setStatus('synced'); break; }
                const by = FB.actor ? { kind: 'agent', name: FB.actor.name } : undefined;
                for (const o of ops) if (o._j != null) { let s = own.get(o.key); if (!s) own.set(o.key, s = new Set()); s.add(o._j); if (s.size > 12) s.delete(s.values().next().value); }
                const r = await api(W('/push'), 'POST', { ops: ops.map((o) => ({ key: o.key, kind: o.kind, data: o.data, base: o.base })), by });
                const sent = new Map(ops.map((o) => [o.key, o]));
                for (const a of r.applied) { const o = sent.get(a.key); meta.items[a.key] = { v: a.version, h: o._h }; if (o._j != null) base.set(a.key, o._j); else base.delete(a.key); }
                saveMeta();
                if (!r.conflicts.length) { setStatus(again ? 'saving' : 'synced'); break; }
                reconcile(FB.ws(), r.conflicts, false);   // merge what others did to the same items, then try again
                setStatus('saving');
            }
        } catch (e) {
            if (e.status === 403) { setStatus('error'); UI.toast(e.message, { bad: true, ms: 7000 }); await pull(true); }
            else if (e.status === 401) { setStatus('error'); UI.toast('Your session ended. Sign in again to keep syncing.', { bad: true, ms: 6000 }); relogin(); }
            else if (e.status === 413) { setStatus('toolarge'); UI.toast(e.message, { bad: true, ms: 9000 }); }
            else { setStatus('offline'); schedule(15000); }
        } finally { pushing = false; if (again) schedule(300); }
    }
    C.flushNow = async function () { if (C.mode !== 'cloud') return; clearTimeout(pushT); while (pushing) await new Promise((r) => setTimeout(r, 60)); await push(); };
    C.syncNow = async function (verbose) { if (C.mode !== 'cloud') return; await C.flushNow(); await pull(); if (verbose && C.status === 'synced') UI.toast('Everything is up to date.'); };
    async function pull(reset) {
        if (C.mode !== 'cloud' || !C.user) return;
        try {
            const r = await api(W('/pull?since=' + (reset ? 0 : meta.seq)));
            if (reset) { meta = { seq: 0, items: {} }; base = new Map(); const ws = E.implode(r.entities.map((x) => ({ key: x.key, kind: x.kind, data: x.data })), { chats: FB.ws().chats }); for (const x of r.entities) { meta.items[x.key] = { v: x.version, h: hashOf(x.data == null ? null : E.stable(x.data)) }; if (x.data != null) base.set(x.key, E.stable(x.data)); } FB.replaceWorkspace(ws, true); }
            else reconcile(FB.ws(), r.entities, false);
            meta.seq = Math.max(meta.seq, r.seq); C.members = r.members; C.role = r.role; saveMeta(); document.body.classList.toggle('readonly', readOnly()); if (!pushing) setStatus('synced'); FB.emit('members');
        } catch (e) { if (e.status === 401) { setStatus('error'); relogin(); } else setStatus('offline'); }
    }
    async function relogin() { const u = await gate(true); C.user = u; setStatus('saving'); schedule(200); connect(); }

    // ---------- live connection ----------
    function connect() {
        if (C.mode !== 'cloud' || !C.user || (sock && sock.readyState <= 1)) return;
        try {
            const proto = location.protocol === 'https:' ? 'wss:' : 'ws:'; sock = new WebSocket(proto + '//' + location.host + W('/live?tab=' + C.tab));
            sock.onopen = () => { retry = 0; C.live = true; setStatus(C.status); sendPresence(); clearInterval(pingT); pingT = setInterval(() => { try { sock.send('{"t":"ping"}'); } catch (e) { /* closing */ } }, 25000); pull(); };
            sock.onmessage = (ev) => { let m; try { m = JSON.parse(ev.data); } catch (e) { return; } onLive(m); };
            sock.onclose = () => { C.live = false; clearInterval(pingT); setStatus(C.status); if (C.user) { retry = Math.min(retry + 1, 6); clearTimeout(sockT); sockT = setTimeout(connect, 1000 * Math.pow(2, retry)); } };
            sock.onerror = () => { try { sock.close(); } catch (e) { /* done */ } };
        } catch (e) { /* no sockets: polling covers it */ }
    }
    function onLive(m) {
        if (m.t === 'hello' || m.t === 'presence') { C.presence = m.presence || m.list || []; FB.emit('presence'); return; }
        if (m.t === 'changes') {
            if (m.t2 === 'members') { pull(); return; }
            if (m.activity && m.activity.length) { for (const a of m.activity) { C.activity = [a].concat(C.activity.filter((x) => x.id !== a.id)).slice(0, 80); if (!(m.by && m.by.id && String(m.by.id) === String(C.user.id) && m.by.kind === 'user')) C.unread++; } FB.emit('activity'); }
            if (m.from === meta.seq) { reconcile(FB.ws(), m.entities || [], false); meta.seq = m.seq; saveMeta(); }
            else pull();
        }
    }
    function sendPresence(extra) { if (!sock || sock.readyState !== 1) return; try { sock.send(JSON.stringify(Object.assign({ t: 'presence', page: C.page || null, editing: !!C.editing, agent: C.agentBusy ? { name: 'Flowbin AI', busy: true } : null }, extra || {}))); } catch (e) { /* closing */ } }
    C.setPage = (id) => { if (C.page === id) return; C.page = id || null; sendPresence(); };
    C.setEditing = (on) => { if (C.editing === !!on) return; C.editing = !!on; sendPresence(); };
    C.setAgentBusy = (on) => { C.agentBusy = !!on; sendPresence(); };
    C.others = (pageId) => C.presence.filter((p) => String(p.id) !== String(C.user && C.user.id) || p.tab !== C.tab).filter((p) => String(p.id) !== String(C.user && C.user.id) && (!pageId || p.page === pageId));
    async function loadActivity() { try { C.activity = (await api(W('/activity?limit=60'))).activity; const seen = parseInt(localStorage.getItem(seenKey + C.wid) || '0', 10); C.unread = C.activity.filter((a) => a.id > seen && !(a.actor_kind === 'user' && a.actor_name === C.user.display)).length; FB.emit('activity'); } catch (e) { /* later */ } }
    C.markSeen = () => { const top = C.activity[0]; if (top) { try { localStorage.setItem(seenKey + C.wid, String(top.id)); } catch (e) { /* fine */ } } C.unread = 0; FB.emit('activity'); };
    C.readOnly = readOnly;
    C.canComment = () => C.role !== 'viewer';

    // ---------- sign out and account actions ----------
    C.signOut = async function () {
        clearTimeout(pushT); try { await push(); } catch (e) { /* checked below */ }
        const left = C.mode === 'cloud' && !readOnly() ? pendingOps().length : 0;
        if (left && !(await UI.confirm('Sign out with unsynced changes?', 'Some changes on this device could not be saved to your account yet. If you sign out now they are lost.', 'Sign out anyway', true))) return;
        try { await api('/api/logout', 'POST'); } catch (e) { /* the cookie ends anyway */ }
        wipeDevice(); location.href = location.pathname;
    };
    function wipeDevice() {   // a shared computer should not keep someone's workspaces or key
        FB.suppressSave = true; clearTimeout(pushT);   // nothing may write the workspace back while the page closes
        try { for (const k of Object.keys(localStorage)) if (/^flowbin_(ws|sync|seen|last)_/.test(k) || k === 'flowbin_ai_v1' || k === 'flowbin_ai_open' || k === 'flowbin_open') localStorage.removeItem(k); } catch (e) { /* fine */ }
    }
    C.wipe = wipeDevice;
    C.switchTo = (id) => { try { localStorage.setItem('flowbin_last_u' + C.user.id, id); } catch (e) { /* fine */ } location.href = location.pathname + '?w=' + id + location.hash; };

    // ---------- the sign-in screen ----------
    function gate(expired, joinCode) {
        return new Promise((resolve) => {
            document.querySelectorAll('.gate').forEach((x) => x.remove());
            let mode = joinCode ? 'up' : 'in';
            const invEl = h('p', { class: 'ginv', style: 'display:none' });   // filled in when the invite has been looked up (the form is never redrawn under the person's hands)
            if (joinCode) fetch('/api/invite/' + encodeURIComponent(joinCode)).then((r) => r.json()).then((d) => { if (d.workspace) { invEl.textContent = ''; invEl.append(h('b', { text: d.by }), ' invited you to join ', h('b', { text: d.workspace }), ' as ' + (d.role === 'viewer' ? 'a viewer' : 'an editor') + '. Sign in or create an account to accept.'); invEl.style.display = ''; } }).catch(() => {});
            const root2 = h('div', { class: 'gate', role: 'dialog', 'aria-modal': 'true', 'aria-label': 'Sign in to Flowbin' });
            const finish = (user) => { root2.classList.add('out'); setTimeout(() => root2.remove(), 220); document.body.classList.remove('gated'); resolve(user); };
            const draw = () => {
                root2.textContent = '';
                const err = h('p', { class: 'gerr', role: 'alert' });
                const user = h('input', { class: 'inp', name: 'username', autocomplete: 'username', placeholder: 'Username', 'aria-label': 'Username', autocapitalize: 'none', spellcheck: 'false', maxlength: 24 });
                const pw = h('input', { class: 'inp', type: 'password', name: 'password', autocomplete: mode === 'in' ? 'current-password' : 'new-password', placeholder: 'Password', 'aria-label': 'Password', maxlength: 200 });
                const form = h('form', { class: 'gform', novalidate: true });
                const submitBtn = h('button', { class: 'btn pri gbtn', type: 'submit', text: mode === 'in' ? 'Sign in' : mode === 'up' ? 'Create account' : 'Reset password' });
                const busy = (b) => { submitBtn.disabled = b; submitBtn.textContent = b ? 'Please wait...' : (mode === 'in' ? 'Sign in' : mode === 'up' ? 'Create account' : 'Reset password'); };
                if (mode === 'in') form.append(user, pw, h('button', { class: 'glink', type: 'button', text: 'Forgot your password?', onclick: () => { mode = 'rec'; draw(); } }));
                if (mode === 'up') { const disp = h('input', { class: 'inp', name: 'display', placeholder: 'Display name (optional)', 'aria-label': 'Display name', maxlength: 40 }); const pw2 = h('input', { class: 'inp', type: 'password', autocomplete: 'new-password', placeholder: 'Confirm password', 'aria-label': 'Confirm password', maxlength: 200 }); form.append(user, disp, pw, pw2, h('p', { class: 'gnote', text: 'Usernames use letters, numbers, dots, dashes and underscores. Passwords need at least 8 characters.' })); form._pw2 = pw2; form._disp = disp; }
                if (mode === 'rec') { const code = h('input', { class: 'inp', placeholder: 'Recovery code (XXXX-XXXX-XXXX-XXXX)', 'aria-label': 'Recovery code', autocomplete: 'off', spellcheck: 'false', maxlength: 24 }); pw.placeholder = 'New password'; form.append(user, code, pw, h('button', { class: 'glink', type: 'button', text: 'Back to sign in', onclick: () => { mode = 'in'; draw(); } })); form._code = code; }
                form.append(err, submitBtn);
                form.addEventListener('submit', async (e) => {
                    e.preventDefault(); err.textContent = '';
                    const u = user.value.trim(), p = pw.value;
                    if (!u || !p) { err.textContent = 'Enter your username and password.'; return; }
                    if (mode === 'up' && p !== form._pw2.value) { err.textContent = 'The two passwords do not match.'; return; }
                    busy(true);
                    try {
                        let r;
                        if (mode === 'in') r = await api('/api/login', 'POST', { username: u, password: p });
                        else if (mode === 'up') r = await api('/api/register', 'POST', { username: u, password: p, display: form._disp.value });
                        else r = await api('/api/recover', 'POST', { username: u, password: p, code: form._code.value });
                        if (r.recovery) showRecovery(r.recovery, r.user, mode === 'rec'); else finish(r.user);
                    } catch (e2) { err.textContent = e2.message; busy(false); }
                });
                const tabs = h('div', { class: 'gtabs', role: 'tablist' }, [['in', 'Sign in'], ['up', 'Create account']].map(([k, t]) => h('button', { class: 'gtab' + (mode === k || (k === 'in' && mode === 'rec') ? ' on' : ''), role: 'tab', type: 'button', onclick: () => { mode = k; draw(); }, text: t })));
                root2.append(
                    h('div', { class: 'gside' }, h('div', { class: 'gbrand' }, h('img', { src: 'logo-white.svg', alt: '', width: 44, height: 34 }), h('b', { text: 'Flowbin' })), h('h1', { text: 'One workspace for documents, data and automation.' }), h('p', { text: 'Sign in to open your workspace on any device. Pages, databases, tasks and workflows stay in sync, and the AI agent works inside them.' }), h('ul', {}, h('li', { text: 'Your AI key stays on your device' }), h('li', { text: 'Passwords are stored as salted hashes' }), h('li', { text: 'Export a full backup at any time' }))),
                    h('div', { class: 'gmain' }, h('div', { class: 'gcard' }, invEl, h('h2', { text: mode === 'rec' ? 'Reset your password' : expired ? 'Your session ended' : mode === 'up' ? 'Create your account' : 'Welcome back' }), mode === 'rec' ? h('p', { class: 'muted sm', text: 'Enter your username, the recovery code you saved when you created the account, and a new password.' }) : tabs, form, h('p', { class: 'gfoot' }, 'Froggy, the Flowbin mascot, is licensed under CC0. ', h('a', { href: 'brand/', text: 'Brand kit' })))));
                setTimeout(() => user.focus(), 30);
            };
            const showRecovery = (code, user, isReset) => {
                root2.textContent = ''; let saved = false;
                const box = h('div', { class: 'recbox', text: code });
                const cb = h('input', { type: 'checkbox', id: 'recsaved', onchange: (e) => { go.disabled = !e.target.checked; } });
                const go = h('button', { class: 'btn pri gbtn', disabled: true, text: 'Continue to Flowbin', onclick: () => finish(user) });
                root2.append(h('div', { class: 'gmain solo' }, h('div', { class: 'gcard' }, h('h2', { text: isReset ? 'Password changed' : 'Account created' }), h('p', { class: 'muted', text: 'This is your recovery code. It is the only way to reset your password if you forget it, because Flowbin has no email address on file. Keep it somewhere safe. It is shown only once.' }), box,
                    h('div', { class: 'row gap wrap' }, h('button', { class: 'btn', type: 'button', onclick: () => { try { navigator.clipboard.writeText(code); UI.toast('Copied.'); } catch (e) { /* fine */ } } }, ico('copy'), 'Copy'), h('button', { class: 'btn', type: 'button', onclick: () => UI.download('flowbin-recovery-code.txt', 'Flowbin recovery code for ' + user.username + '\n\n' + code + '\n\nKeep this file private. Anyone with this code and your username can reset your password.\n') }, ico('download'), 'Download')),
                    h('label', { class: 'flab inline gcheck' }, cb, h('span', { text: 'I have saved my recovery code' })), go)));
            };
            document.body.classList.add('gated'); document.body.append(root2); draw();
        });
    }
    C.reauth = relogin;
    C.account = {
        async rename(display) { const r = await api('/api/account', 'PATCH', { display }); C.user = r.user; return r.user; },
        async password(current, next) { return api('/api/password', 'POST', { current, new: next }); },
        async recovery(password) { return (await api('/api/recovery', 'POST', { password })).recovery; },
        async sessions() { return (await api('/api/sessions')).sessions; },
        async signOutOthers() { return api('/api/signout-others', 'POST'); },
        async remove(password) { await api('/api/account', 'DELETE', { password }); wipeDevice(); }
    };
})(typeof window !== 'undefined' ? window : globalThis);
