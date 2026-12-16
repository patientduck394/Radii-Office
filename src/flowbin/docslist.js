/* Flowbin Docslist (Unlicense / CC0): a class-style board. A Docslist holds items (info, links, files, shared pages, private worksheets) that open big when clicked.
   Items marked as assignments can be inbooked: sent to the Inbooks list, which only staff (and the sender) can read.
   The lists live in the workspace settings as "dl:<list>" and "dl:<list>:<item>", so they sync like everything else. Private worksheets and Inbooks live on the server. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico;
    const C = () => FB.cloud;
    const COLORS = ['#6fd42f', '#3d8bff', '#ff8a1f', '#b06bff', '#22d3ee', '#ff5c7a', '#f5c542'];
    const uid = () => Math.random().toString(36).slice(2, 9);
    const ro = () => { try { return !!C().readOnly(); } catch (e) { return false; } };
    const cloud = () => C().mode === 'cloud' && !!C().user;
    const meUser = () => (C() && C().user) || {};
    const staffNow = () => { if (!cloud()) return true; const u = meUser(); if (C().role === 'owner') return true; const p = ((C().members || {}).people || []).find((x) => String(x.id) === String(u.id)); return !!(p && p.staff); };
    const safeUrl = (u) => { try { const x = new URL(String(u || '').trim(), location.href); return /^https?:$/.test(x.protocol) ? x.href : ''; } catch (e) { return ''; } };
    const settings = () => FB.settings();
    const S = (k, v) => FB.setSetting(k, v);
    const lists = () => Object.keys(settings()).filter((k) => /^dl:[\w.-]+$/.test(k) && settings()[k]).map((k) => settings()[k]).sort((a, b) => (a.created || 0) - (b.created || 0));
    const listOf = (id) => settings()['dl:' + id] || null;
    const itemsOf = (lid) => Object.keys(settings()).filter((k) => k.startsWith('dl:' + lid + ':') && settings()[k]).map((k) => settings()[k]);
    const itemOf = (lid, iid) => settings()['dl:' + lid + ':' + iid] || null;
    const allAssignments = () => { const out = []; for (const l of lists()) for (const it of itemsOf(l.id)) if (it.assign) out.push({ l, it }); return out; };
    const KIND = { link: ['link', 'Link'], file: ['file', 'File'], page: ['users', 'Shared page'], work: ['lock', 'Private worksheet'] };
    const typeOf = (it) => (it.assign ? 'Assignment' : (it.atts || []).length ? 'Material' : 'Info');
    const dueText = (d) => { if (!d) return ''; return 'Due ' + UI.fmtDate(d); };
    const isLate = (it, mine) => !!(it.assign && it.due && it.due < FB.today() && !mine);
    const go = (hash) => { location.hash = hash; };
    const lan = (w) => h('img', { class: 'lanmark', src: 'brand/assets/lan-brown.svg', width: w, height: Math.round(w * 0.642), alt: 'Lan, the otter' });

    // ---------- the server side: private copies and inbooks ----------
    const API = (p) => '/api/w/' + C().wid + '/dl' + p;
    const lsKey = (l, i) => 'flowbin_dlwork_' + (C().wid || 'local') + '_' + l + '_' + i;
    const Work = {
        async get(l, i, start) {
            let v = null;
            if (cloud()) { try { const r = await C().api(API('/work?list=' + encodeURIComponent(l) + '&item=' + encodeURIComponent(i)), 'GET'); v = r.content; } catch (e) { v = null; } }
            else { try { v = localStorage.getItem(lsKey(l, i)); } catch (e) { v = null; } }
            return v == null ? (start || '') : v;
        },
        async put(l, i, text) {
            if (cloud()) await C().api(API('/work'), 'PUT', { list: l, item: i, content: text });
            else { try { localStorage.setItem(lsKey(l, i), text); } catch (e) { throw new Error('This browser has no room left to keep your work.'); } }
        },
    };
    let mineCache = null, staffCount = 0;
    async function loadInbooks() { if (!cloud()) return { staff: true, inbooks: [] }; const r = await C().api(API('/inbooks'), 'GET'); mineCache = new Map(); for (const b of r.inbooks) if (String(b.user_id) === String(meUser().id)) mineCache.set(b.list_id + '/' + b.item_id, b); staffCount = r.staff ? r.inbooks.filter((b) => b.status === 'submitted').length : 0; paintBadge(); return r; }
    function paintBadge() { for (const e of document.querySelectorAll('.dlbadge')) { e.textContent = staffCount ? String(staffCount) : ''; e.hidden = !staffCount; } }
    const mineFor = (l, i) => (mineCache ? mineCache.get(l + '/' + i) : null) || null;
    const STATUS = { submitted: ['Inbooked', 'c-blue'], returned: ['Returned', 'c-orange'], done: ['Done', 'c-green'] };
    const statusTag = (b) => (b ? h('span', { class: 'tagc ' + STATUS[b.status][1], text: STATUS[b.status][0] }) : null);

    // what an item sends when it is inbooked: the person's own work and what they attached
    async function compose(l, it, note) {
        const parts = [];
        for (const a of it.atts || []) {
            if (a.kind === 'work') parts.push('## ' + (a.title || 'My work') + '\n\n' + (await Work.get(l.id, it.id + '-' + a.id, a.template)));
            else if (a.kind === 'page') { const p = FB.get(a.ref); if (p) parts.push('## ' + p.title + ' (shared page)\n\n' + (p.body || '')); }
            else if (a.kind === 'file') { const f = FB.listFiles().find((x) => x.id === a.ref); if (f) parts.push('## ' + f.name + ' (file)\n\n' + String(f.content || '')); }
        }
        let text = parts.join('\n\n');
        if (note) text = '> ' + note.replace(/\n/g, '\n> ') + '\n\n' + text;
        return text.trim() || '(Marked as handed in.)';
    }
    async function inbook(pairs, note) {
        if (!cloud()) { UI.toast('Inbooks need a shared workspace you are signed in to. Staff cannot see work kept only on this device.', { bad: true, ms: 7000 }); return false; }
        const items = [];
        for (const { l, it } of pairs) items.push({ list: l.id, item: it.id, listTitle: l.title, title: it.title, kind: (it.atts || []).some((a) => a.kind === 'work') ? 'work' : 'text', content: await compose(l, it, note) });
        // 'work' is only a label here: the text above already holds the person's own copy
        for (const x of items) x.kind = x.kind === 'work' ? 'text' : x.kind;
        try { const r = await C().api(API('/inbook'), 'POST', { items }); await loadInbooks(); UI.toast(r.done.length === 1 ? 'Sent to Inbooks!' : r.done.length + ' assignments sent to Inbooks!'); return true; }
        catch (e) { UI.toast(e.message || 'Could not send that.', { bad: true }); return false; }
    }


    // ---------- your apps' documents, through the read-only documents bridge (docs-bridge.html on radii-office.com) ----------
    const Bridge = (() => {
        let frame = null, ready = null, seq = 0, origin = ''; const pend = new Map();
        const url = () => root.RADII_DOCS_BRIDGE || (/^(localhost|127\.0\.0\.1)$/.test(location.hostname) ? location.origin + '/docs-bridge.html' : /(^|\.)radii-office\.(com|pages\.dev)$/.test(location.hostname) && !/^flowbin\./.test(location.hostname) ? location.origin + '/docs-bridge' : 'https://radii-office.com/docs-bridge');   // the clean address: the .html one redirects, and the redirect would lose the frame rule
        function open() {
            if (ready) return ready;
            ready = new Promise((ok, no) => {
                const u = new URL(url(), location.href); origin = u.origin;
                const t = setTimeout(() => { ready = null; if (frame) frame.remove(); frame = null; no(new Error('Your apps did not answer.')); }, 9000);
                root.addEventListener('message', (e) => {
                    if (e.origin !== origin) return; const m = e.data; if (!m || m.docs !== 1) return;
                    if (m.event === 'ready') { clearTimeout(t); ok(); return; }
                    const p = pend.get(m.id); if (p) { pend.delete(m.id); if (m.ok) p.ok(m); else p.no(new Error(m.error || 'That did not work.')); }
                });
                frame = document.createElement('iframe'); frame.hidden = true; frame.setAttribute('aria-hidden', 'true'); frame.title = 'Radii documents'; frame.src = u.href; document.body.append(frame);
            });
            return ready;
        }
        async function ask(op, extra) {
            await open();
            return new Promise((ok, no) => { const id = ++seq; pend.set(id, { ok, no }); frame.contentWindow.postMessage(Object.assign({ docs: 1, id, op }, extra || {}), origin); setTimeout(() => { if (pend.delete(id)) no(new Error('Your apps did not answer.')); }, 9000); });
        }
        return { ask };
    })();

    // ---------- the home screen: every list ----------
    function homeView() {
        const el = h('div', { class: 'screen dlscreen' });
        const draw = () => {
            el.textContent = ''; const ls = lists(); const can = !ro();
            el.append(h('div', { class: 'scrhead' }, h('div', { class: 'dlheadwrap' }, lan(54), h('div', {}, h('h1', { text: 'Docslist' }), h('p', { class: 'muted', text: 'Boards of documents, links and work. Open an item to enlarge it. Assignments can be inbooked for staff to read.' }))),
                h('div', { class: 'row gap' }, can ? h('button', { class: 'btn pri', onclick: () => editList() }, ico('plus'), ' New list') : null, h('button', { class: 'btn', onclick: () => go('#/inbooks') }, ico('inbox'), ' Inbooks'))));
            const up = allAssignments().filter((x) => !(mineFor(x.l.id, x.it.id))).sort((a, b) => String(a.it.due || '9999').localeCompare(String(b.it.due || '9999'))).slice(0, 6);
            if (up.length) el.append(h('section', { class: 'card dlsoon' }, h('h3', { text: 'To hand in' }), up.map((x) => h('button', { class: 'dlsrow', onclick: () => { go('#/docslist/' + x.l.id); setTimeout(() => openItem(x.l, x.it), 60); } }, h('i', { class: 'dldot', style: 'background:' + x.l.color }), h('span', { class: 'dlst', text: x.it.title }), h('small', { class: 'muted', text: x.l.title }), x.it.due ? h('span', { class: 'tagc ' + (isLate(x.it, null) ? 'c-red' : 'c-gray'), text: dueText(x.it.due) }) : null))));
            if (!ls.length) { el.append(h('div', { class: 'empty' }, lan(110), h('p', { text: 'No Docslists yet.' }), h('p', { class: 'muted', text: can ? 'Make one for a class, a project or a team. Add items, attach links and files, and mark the ones people should hand in.' : 'Nothing has been shared with you yet.' }), can ? h('button', { class: 'btn pri', onclick: () => editList() }, 'Make the first list') : null)); return; }
            el.append(h('div', { class: 'dlgrid' }, ls.map((l) => {
                const its = itemsOf(l.id), asg = its.filter((i) => i.assign);
                return h('button', { class: 'dlcard', style: '--dl:' + l.color, onclick: () => go('#/docslist/' + l.id), 'aria-label': 'Open ' + l.title }, h('div', { class: 'dlband' }, ico('graduation-cap')), h('div', { class: 'dlcb' }, h('b', { text: l.title }), h('p', { class: 'muted sm', text: l.desc || 'No description' }), h('small', { class: 'muted', text: its.length + ' item' + (its.length === 1 ? '' : 's') + (asg.length ? ' · ' + asg.length + ' to hand in' : '') })));
            })));
        };
        draw(); loadInbooks().then(draw).catch(() => {});
        const off = FB.subscribe((k) => { if (!el.isConnected) { off(); return; } if (k === 'settings' || k === 'restore') draw(); });
        return el;
    }

    function editList(l) {
        const cur = l || { id: uid(), title: '', desc: '', color: COLORS[0], created: Date.now() };
        const t = h('input', { class: 'inp', value: cur.title, placeholder: 'For example: Biology, period 3', 'aria-label': 'List name' }), d = h('textarea', { class: 'inp', rows: 3, placeholder: 'What is this list for?', 'aria-label': 'Description' }); d.value = cur.desc || '';
        let col = cur.color; const cols = h('div', { class: 'hpick' });
        const paint = () => { cols.textContent = ''; COLORS.forEach((c) => cols.append(h('button', { class: 'hp' + (c === col ? ' on' : ''), style: 'background:' + c, 'aria-label': 'Color ' + c, onclick: () => { col = c; paint(); } }))); };
        paint();
        UI.modal(l ? 'Edit list' : 'New Docslist', h('div', { class: 'hform' }, t, d, h('label', { class: 'muted sm', text: 'Color' }), cols), { footer: (close) => [l ? h('button', { class: 'btn danger', onclick: async () => { if (await UI.confirm('Delete this list?', 'The list and all its items are removed for everyone. Work that was inbooked stays with the staff.', 'Delete', true)) { for (const k of Object.keys(settings())) if (k === 'dl:' + l.id || k.startsWith('dl:' + l.id + ':')) S(k, null); close(); go('#/docslist'); } } }, 'Delete') : null, h('span', { class: 'grow' }), h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Save', onclick: () => { const n = t.value.trim(); if (!n) { t.focus(); return; } S('dl:' + cur.id, Object.assign({}, cur, { title: n.slice(0, 80), desc: d.value.trim().slice(0, 300), color: col, by: cur.by || meUser().display || 'Someone' })); close(); if (!l) go('#/docslist/' + cur.id); } })] });
    }

    // ---------- one list ----------
    function listView(lid) {
        const el = h('div', { class: 'screen dlscreen' });
        let q = '';
        const draw = () => {
            const l = listOf(lid); el.textContent = '';
            if (!l) { el.append(h('div', { class: 'empty' }, h('p', { text: 'That list is gone.' }), h('button', { class: 'btn', onclick: () => go('#/docslist') }, 'Back to Docslist'))); return; }
            const can = !ro(), its = itemsOf(lid), asg = its.filter((i) => i.assign);
            el.append(h('div', { class: 'dlhero', style: '--dl:' + l.color }, h('button', { class: 'linkbtn', onclick: () => go('#/docslist') }, '← All lists'), h('h1', { text: l.title }), l.desc ? h('p', { text: l.desc }) : null,
                h('div', { class: 'row gap wrap' }, can ? h('button', { class: 'btn pri', onclick: () => editItem(l) }, ico('plus'), ' Add item') : null,
                    asg.length ? h('button', { class: 'btn', onclick: () => inbookAll(asg.map((it) => ({ l, it }))) }, ico('send'), ' Inbook all assignments') : null,
                    can ? h('button', { class: 'btn', onclick: () => editList(l) }, ico('pencil'), ' Edit list') : null, h('button', { class: 'btn', onclick: () => go('#/inbooks') }, ico('inbox'), ' Inbooks'))));
            const search = h('input', { class: 'inp dlsearch', type: 'search', placeholder: 'Search this list', 'aria-label': 'Search this list', value: q, oninput: (e) => { q = e.target.value; paintItems(); } });
            const box = h('div', { class: 'dlitems' }); el.append(search, box);
            function paintItems() {
                box.textContent = ''; const s = q.trim().toLowerCase();
                const shown = its.filter((i) => !s || (i.title + ' ' + (i.text || '') + ' ' + (i.topic || '')).toLowerCase().includes(s)).sort((a, b) => (b.created || 0) - (a.created || 0));
                if (!shown.length) { box.append(h('p', { class: 'muted pad', text: its.length ? 'Nothing matches that.' : (can ? 'This list is empty. Add the first item!' : 'Nothing here yet.') })); return; }
                const topics = [...new Set(shown.map((i) => i.topic || ''))].sort((a, b) => (a === '' ? -1 : b === '' ? 1 : a.localeCompare(b)));
                for (const tp of topics) {
                    if (tp) box.append(h('h3', { class: 'dltopic', text: tp }));
                    for (const it of shown.filter((i) => (i.topic || '') === tp)) {
                        const mine = mineFor(lid, it.id), a0 = (it.atts || []);
                        box.append(h('button', { class: 'dlitem', style: '--dl:' + l.color, onclick: () => openItem(l, it) }, h('span', { class: 'dlic' }, ico(it.assign ? 'clipboard-check' : a0.length ? 'paperclip' : 'megaphone')),
                            h('span', { class: 'dlmain' }, h('b', { text: it.title }), h('small', { class: 'muted', text: (it.text || '').replace(/[#*_`>\[\]]/g, '').slice(0, 110) || a0.map((a) => KIND[a.kind] ? KIND[a.kind][1] : '').join(', ') })),
                            h('span', { class: 'dlmeta' }, it.assign ? h('span', { class: 'tagc ' + (isLate(it, mine) ? 'c-red' : 'c-gray'), text: typeOf(it) + (it.due ? ' · ' + dueText(it.due) : '') }) : h('span', { class: 'tagc', text: typeOf(it) }), statusTag(mine), a0.length ? h('small', { class: 'muted', text: a0.length + ' attached' }) : null)));
                    }
                }
            }
            paintItems();
        };
        draw(); loadInbooks().then(draw).catch(() => {});
        const off = FB.subscribe((k) => { if (!el.isConnected) { off(); return; } if (k === 'settings' || k === 'restore' || k === 'file' || k === 'page-edit') { if (!el.querySelector('.dlsearch:focus')) draw(); } });
        return el;
    }
    async function inbookAll(pairs) {
        if (!pairs.length) { UI.toast('There are no assignments to inbook.'); return; }
        if (!(await UI.confirm('Inbook all assignments?', 'This sends ' + pairs.length + ' assignment' + (pairs.length === 1 ? '' : 's') + ' with your current work to the Inbooks list, where staff can read ' + (pairs.length === 1 ? 'it' : 'them') + '. You can inbook again later if you change something.', 'Inbook all'))) return;
        if (await inbook(pairs, '')) { const el = document.querySelector('.dlscreen'); if (el) FB.emit('settings'); }
    }

    // ---------- add or edit an item ----------
    function editItem(l, it) {
        const cur = it ? JSON.parse(JSON.stringify(it)) : { id: uid(), list: l.id, title: '', text: '', topic: '', assign: false, due: '', atts: [], created: Date.now(), by: meUser().display || 'Someone' };
        const t = h('input', { class: 'inp', value: cur.title, placeholder: 'Title', 'aria-label': 'Title' }), tx = h('textarea', { class: 'inp', rows: 5, placeholder: 'Instructions or information (Keydown works here)', 'aria-label': 'Text' }); tx.value = cur.text || '';
        const topics = [...new Set(itemsOf(l.id).map((i) => i.topic).filter(Boolean))];
        const tp = h('input', { class: 'inp', value: cur.topic || '', list: 'dltopics', placeholder: 'Topic (optional)', 'aria-label': 'Topic' }); const dl = h('datalist', { id: 'dltopics' }, topics.map((x) => h('option', { value: x })));
        const as = h('input', { type: 'checkbox', id: 'dlasg' }); as.checked = !!cur.assign; const due = h('input', { class: 'inp', type: 'date', value: cur.due || '', 'aria-label': 'Due date' });
        const attBox = h('div', { class: 'dlatts' });
        const paintAtts = () => {
            attBox.textContent = '';
            for (const a of cur.atts) attBox.append(h('div', { class: 'dlatt' }, ico(KIND[a.kind][0]), h('span', { class: 'dlatn' }, h('b', { text: a.title || KIND[a.kind][1] }), h('small', { class: 'muted', text: KIND[a.kind][1] + (a.kind === 'link' ? ' · ' + a.url : '') + (a.from ? ' · from ' + a.from : '') })), h('button', { class: 'ibtn', title: 'Remove', 'aria-label': 'Remove ' + (a.title || 'attachment'), onclick: () => { cur.atts = cur.atts.filter((x) => x !== a); paintAtts(); } }, ico('x'))));
            if (!cur.atts.length) attBox.append(h('p', { class: 'muted sm', text: 'Nothing attached yet.' }));
        };
        paintAtts();
        const addBar = h('div', { class: 'row gap wrap' },
            h('button', { class: 'btn sm', onclick: () => addAtt('link') }, ico('link'), ' Link'), h('button', { class: 'btn sm', onclick: () => addAtt('file') }, ico('file'), ' File'),
            h('button', { class: 'btn sm', onclick: () => addAtt('page') }, ico('users'), ' Shared page'), h('button', { class: 'btn sm', onclick: () => addAtt('work') }, ico('lock'), ' Private worksheet'),
            h('button', { class: 'btn sm pri', onclick: () => fromApp() }, ico('upload'), ' Insert from an app'));

        // insert a document you have been working on in one of your apps (Writeout, Bitbook, Humidnotes). It can stay ONE live shared copy in this workspace,
        // or become a copy for each person that they can inbook. (A file from this computer, a file in Files and a page are the "more" sources.)
        function fromApp() {
            const SRC = [['apps', 'Your apps'], ['upload', 'A file from this computer'], ['file', 'A file in Files'], ['page', 'A page here']];
            let srcKey = 'apps', chosen = null, upText = '', upName = '';
            const tabs = h('div', { class: 'sp-tabs dltabs', role: 'tablist' }); const pick = h('div', { class: 'dlpick' });
            const nm = h('input', { class: 'inp', placeholder: 'Name shown on the item', 'aria-label': 'Name' });
            const mode = (v, title, sub, on) => h('label', { class: 'checkrow dlmode' }, h('input', { type: 'radio', name: 'dlmode', value: v, checked: !!on }), h('span', {}, h('b', { text: title }), h('small', { class: 'muted', text: ' ' + sub })));
            const modes = h('div', { class: 'dlmodes' }, mode('shared', 'Collaborative', 'One live copy in this workspace that everyone who can edit works on together.', true), mode('copy', 'A copy for each person', 'Everyone gets their own private copy that they can inbook.'));
            let fsel = null, psel = null;
            const drawTabs = () => { tabs.textContent = ''; SRC.forEach(([k, t]) => tabs.append(h('button', { class: srcKey === k ? 'on' : '', role: 'tab', 'aria-selected': String(srcKey === k), onclick: () => { srcKey = k; chosen = null; drawTabs(); draw(); } }, t))); };
            async function draw() {
                pick.textContent = ''; fsel = psel = null;
                if (srcKey === 'apps') {
                    const status = h('p', { class: 'muted sm', text: 'Looking for your documents…' }); const q = h('input', { class: 'inp dlsearch', type: 'search', placeholder: 'Search your documents', 'aria-label': 'Search your documents' }); const list = h('div', { class: 'dlappl', role: 'listbox', 'aria-label': 'Your documents' });
                    pick.append(q, status, list);
                    let docs = [];
                    try { docs = (await Bridge.ask('list')).items; } catch (e) { status.textContent = 'Could not reach your apps (' + (e.message || 'no answer') + '). Open Flowbin at radii-office.com or flowbin.radii-office.com in the same browser you write in.'; return; }
                    if (srcKey !== 'apps') return;
                    const paint = () => {
                        const s = q.value.trim().toLowerCase(); list.textContent = '';
                        const shown = docs.filter((d) => !s || (d.title + ' ' + d.appName).toLowerCase().includes(s));
                        status.textContent = docs.length ? (shown.length ? docs.length + ' document' + (docs.length === 1 ? '' : 's') + ' found in Writeout, Bitbook and Humidnotes. Pick one.' : 'Nothing matches that.') : 'No documents yet. Write something in Writeout, Bitbook or Humidnotes in this browser and it shows up here.';
                        for (const d of shown) list.append(h('button', { class: 'dlappr' + (chosen === d ? ' on' : ''), role: 'option', 'aria-selected': String(chosen === d), onclick: () => { chosen = d; if (!nm.value.trim() || nm.dataset.auto) { nm.value = d.title; nm.dataset.auto = '1'; } paint(); } }, h('span', { class: 'tagc c-gray', text: d.appName }), h('span', { class: 'dlappt' }, h('b', { text: d.title }), h('small', { class: 'muted', text: (d.chars || 0) + ' characters' + (d.modified ? ' · ' + UI.ago(d.modified) : '') }))));
                    };
                    q.addEventListener('input', paint); paint();
                }
                else if (srcKey === 'upload') { const up = h('input', { type: 'file', class: 'inp', 'aria-label': 'Choose a file', accept: '.kd,.md,.txt,.csv,.tsv,.json,.html,.css,.js,.tk,.kn,.ka,.kh,.ks,.kv,.kc,text/*,application/json', onchange: async () => { const f = up.files[0]; if (!f) return; if (f.size > 400000) { UI.toast('That file is too big. Keep it under about 400 KB of text.', { bad: true }); up.value = ''; return; } const t = await f.text(); if (t.includes('\u0000')) { UI.toast('That looks like a picture or program, not a text document.', { bad: true }); up.value = ''; return; } upText = t; upName = f.name; if (!nm.value.trim()) nm.value = f.name; } }); pick.append(up); }
                else if (srcKey === 'file') { const fs = FB.listFiles(); if (!fs.length) pick.append(h('p', { class: 'muted sm', text: 'There are no files in this workspace yet.' })); else { fsel = h('select', { class: 'sel', 'aria-label': 'File' }, fs.map((x) => h('option', { value: x.id, text: x.name }))); pick.append(fsel); } }
                else { const ps = Object.values(FB.pages()).filter((p) => !p.trashed && p.type !== 'database'); if (!ps.length) pick.append(h('p', { class: 'muted sm', text: 'There are no pages yet.' })); else { psel = h('select', { class: 'sel', 'aria-label': 'Page' }, ps.map((x) => h('option', { value: x.id, text: x.title || 'Untitled' }))); pick.append(psel); } }
            }
            const uniqueName = (n) => { const have = new Set(FB.listFiles().map((x) => x.name.toLowerCase())); if (!have.has(n.toLowerCase())) return n; const m = /^(.*?)(\.[^.]*)?$/.exec(n); for (let i = 2; i < 99; i++) { const c = m[1] + ' (' + i + ')' + (m[2] || ''); if (!have.has(c.toLowerCase())) return c; } return n; };
            drawTabs(); draw();
            UI.modal('Insert from an app', h('div', { class: 'hform' }, h('p', { class: 'muted sm', text: 'Pick a document you have been working on, then choose how people use it. Your original stays where it is.' }), tabs, pick, nm, modes), { wide: true, footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Insert', onclick: async (ev) => {
                const shared = document.querySelector('input[name="dlmode"]:checked').value === 'shared'; let text = '', name = '', page = null, file = null;
                if (srcKey === 'apps') {
                    if (!chosen) { UI.toast('Pick a document first.', { bad: true }); return; }
                    ev.target.disabled = true; try { const r = await Bridge.ask('read', { app: chosen.app, doc: chosen.doc, tab: chosen.tab }); text = r.text; } catch (e) { ev.target.disabled = false; UI.toast(e.message || 'Could not read that document.', { bad: true }); return; }
                    name = chosen.title.replace(/[\\/:*?"<>|]+/g, '-') + '.kd'; ev.target.disabled = false;
                }
                else if (srcKey === 'upload') { if (!upName) { UI.toast('Choose a file first.', { bad: true }); return; } text = upText; name = upName; }
                else if (srcKey === 'file') { if (!fsel) return; file = FB.listFiles().find((x) => x.id === fsel.value); if (!file) return; text = String(file.content || ''); name = file.name; }
                else { if (!psel) return; page = FB.get(psel.value); if (!page) return; text = String(page.body || ''); name = page.title || 'Page'; }
                const title = nm.value.trim().slice(0, 80) || name; const from = srcKey === 'apps' ? chosen.appName + ': ' + chosen.title : name;
                if (shared) {
                    if (page) cur.atts.push({ id: uid(), kind: 'page', ref: page.id, title, from });
                    else { let f = file; if (!f) f = FB.writeFile(uniqueName(name), text, { by: meUser().display || 'you' }).file; cur.atts.push({ id: uid(), kind: 'file', ref: f.id, title, from }); }
                } else {
                    if (text.length > 40000) { UI.toast('That document is too long to hand out as copies (about 40,000 characters). Make it collaborative instead.', { bad: true, ms: 6000 }); return; }
                    cur.atts.push({ id: uid(), kind: 'work', title, template: text, from });
                }
                paintAtts(); close();
            } })] });
        }
        function addAtt(kind) {
            const f = { id: uid(), kind }; let body;
            const nm = h('input', { class: 'inp', placeholder: 'Name shown on the item', 'aria-label': 'Name' });
            if (kind === 'link') { const u = h('input', { class: 'inp', placeholder: 'https://', 'aria-label': 'Address' }); body = [nm, u]; f._get = () => { f.url = safeUrl(u.value); return f.url ? true : 'Type a web address that starts with http:// or https://.'; }; }
            else if (kind === 'file') { const fs = FB.listFiles(); if (!fs.length) { UI.toast('There are no files in this workspace yet. Make one in Files first.', { bad: true }); return; } const sel = h('select', { class: 'sel', 'aria-label': 'File' }, fs.map((x) => h('option', { value: x.id, text: x.name }))); body = [h('p', { class: 'muted sm', text: 'Everyone in the workspace can open this file from the item.' }), nm, sel]; f._get = () => { f.ref = sel.value; if (!nm.value.trim()) nm.value = (fs.find((x) => x.id === f.ref) || {}).name || ''; return true; }; }
            else if (kind === 'page') { const ps = Object.values(FB.pages()).filter((p) => !p.trashed && p.type !== 'database'); if (!ps.length) { UI.toast('There are no pages yet.', { bad: true }); return; } const sel = h('select', { class: 'sel', 'aria-label': 'Page' }, ps.map((x) => h('option', { value: x.id, text: x.title || 'Untitled' }))); body = [h('p', { class: 'muted sm', text: 'A shared page is one live copy. Everyone with edit rights works on the same page together.' }), nm, sel]; f._get = () => { f.ref = sel.value; if (!nm.value.trim()) nm.value = (ps.find((x) => x.id === f.ref) || {}).title || ''; return true; }; }
            else { const tpl = h('textarea', { class: 'inp', rows: 6, placeholder: 'Starting text for everyone (optional)', 'aria-label': 'Starting text' }); body = [h('p', { class: 'muted sm', text: 'Each person gets their own private copy of this worksheet. Only they can see it until they inbook it.' }), nm, tpl]; f._get = () => { f.template = tpl.value.slice(0, 20000); if (!nm.value.trim()) nm.value = 'Worksheet'; return true; }; }
            UI.modal('Attach ' + KIND[kind][1].toLowerCase(), h('div', { class: 'hform' }, body), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Attach', onclick: () => { const r = f._get(); if (r !== true) { UI.toast(r, { bad: true }); return; } f.title = nm.value.trim().slice(0, 80); delete f._get; cur.atts.push(f); paintAtts(); close(); } })] });
        }
        UI.modal(it ? 'Edit item' : 'Add item to ' + l.title, h('div', { class: 'hform dlform' }, t, tx, tp, dl, h('label', { class: 'checkrow' }, as, h('span', { text: 'This is an assignment (people can inbook it)' })), h('label', { class: 'muted sm', text: 'Due date (optional)' }), due, h('label', { class: 'muted sm', text: 'Attachments' }), attBox, addBar), { wide: true, footer: (close) => [it ? h('button', { class: 'btn danger', onclick: async () => { if (await UI.confirm('Delete this item?', 'It is removed from the list for everyone.', 'Delete', true)) { S('dl:' + l.id + ':' + it.id, null); close(); } } }, 'Delete') : null, h('span', { class: 'grow' }), h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Save', onclick: () => { const n = t.value.trim(); if (!n) { t.focus(); return; } cur.title = n.slice(0, 120); cur.text = tx.value.slice(0, 20000); cur.topic = tp.value.trim().slice(0, 40); cur.assign = as.checked; cur.due = due.value || ''; S('dl:' + l.id + ':' + cur.id, cur); close(); } })] });
    }

    // ---------- one item, enlarged ----------
    async function openItem(l, it) {
        it = itemOf(l.id, it.id) || it;
        const body = h('div', { class: 'dlbig' }); const can = !ro();
        const head = h('div', { class: 'dlbh' }, h('span', { class: 'tagc', text: typeOf(it) }), it.topic ? h('span', { class: 'tagc c-gray', text: it.topic }) : null, it.due ? h('span', { class: 'tagc ' + (isLate(it, mineFor(l.id, it.id)) ? 'c-red' : 'c-gray'), text: dueText(it.due) }) : null, h('small', { class: 'muted', text: 'Added by ' + (it.by || 'someone') + ' ' + UI.ago(it.created || Date.now()) }));
        body.append(head);
        if (it.text) body.append(UI.kd(h('div', { class: 'dltext pbody' }), it.text));
        const note = h('textarea', { class: 'inp', rows: 2, placeholder: 'Add a note for the staff (optional)', 'aria-label': 'Note for staff' });
        const savers = [];
        for (const a of it.atts || []) {
            const sec = h('section', { class: 'dlatsec' }, h('div', { class: 'dlath' }, ico(KIND[a.kind][0]), h('b', { text: a.title || KIND[a.kind][1] }), h('small', { class: 'muted', text: KIND[a.kind][1] })));
            if (a.kind === 'link') { const u = safeUrl(a.url); sec.append(u ? h('a', { class: 'btn', href: u, target: '_blank', rel: 'noopener noreferrer' }, ico('globe'), ' Open ' + (u.length > 50 ? u.slice(0, 50) + '…' : u)) : h('p', { class: 'muted', text: 'This link is not a safe web address.' })); }
            else if (a.kind === 'file') {
                const f = FB.listFiles().find((x) => x.id === a.ref);
                if (!f) sec.append(h('p', { class: 'muted', text: 'This file was removed.' }));
                else if (!ro()) {   // collaborative: everyone who can edit works on this one live copy
                    const ta = h('textarea', { class: 'inp dlwork', rows: 10, 'aria-label': f.name }); ta.value = String(f.content || ''); let t = null; const stat = h('small', { class: 'muted', text: 'Shared copy. Changes save for everyone.' });
                    ta.addEventListener('input', () => { stat.textContent = 'Typing…'; clearTimeout(t); t = setTimeout(() => { FB.writeFile(f.name, ta.value); stat.textContent = 'Saved for everyone.'; }, 700); });
                    const sub = FB.subscribe((k) => { if (!ta.isConnected) { sub(); return; } if (k === 'file' && document.activeElement !== ta) { const g = FB.listFiles().find((x) => x.id === a.ref); if (g && g.content !== ta.value) ta.value = g.content; } });
                    sec.append(h('p', { class: 'muted sm', text: 'Collaborative: everyone who can edit works on this one live file.' }), ta, h('div', { class: 'row gap' }, h('button', { class: 'btn sm', onclick: () => UI.download(f.name, ta.value) }, ico('download'), ' Download'), stat));
                } else { const pre = h('pre', { class: 'dlpre' }); pre.textContent = String(f.content || '').slice(0, 6000) + (String(f.content || '').length > 6000 ? '\n…' : ''); sec.append(h('div', { class: 'row gap' }, h('button', { class: 'btn sm', onclick: () => UI.download(f.name, f.content || '') }, ico('download'), ' Download'), h('button', { class: 'btn sm', onclick: () => go('#/files') }, 'Open Files')), pre); }
            } else if (a.kind === 'page') {
                const p = FB.get(a.ref);
                if (!p || p.trashed) sec.append(h('p', { class: 'muted', text: 'This page was removed.' }));
                else { sec.append(h('p', { class: 'muted sm', text: 'Shared page: everyone works on the same live copy.' }), h('button', { class: 'btn', onclick: () => { document.querySelector('.backdrop') && document.querySelector('.backdrop').remove(); go('#/p/' + p.id); } }, ico('users'), ' Open ' + (p.title || 'page')), UI.kd(h('div', { class: 'dlprev pbody' }), String(p.body || '').slice(0, 2500))); }
            } else {
                const key = it.id + '-' + a.id; const ta = h('textarea', { class: 'inp dlwork', rows: 10, 'aria-label': a.title || 'My work', disabled: true }); const stat = h('small', { class: 'muted', text: 'Loading your copy…' }); const prev = h('div', { class: 'dlprev pbody', hidden: true });
                let timer = null, dirty = false, tab = 'edit';
                const save = async () => { clearTimeout(timer); if (!dirty) return; dirty = false; stat.textContent = 'Saving…'; try { await Work.put(l.id, key, ta.value); stat.textContent = 'Saved. Only you can see this copy.'; } catch (e) { dirty = true; stat.textContent = e.message || 'Could not save.'; } };
                ta.addEventListener('input', () => { dirty = true; stat.textContent = 'Typing…'; clearTimeout(timer); timer = setTimeout(save, 900); });
                const tog = h('button', { class: 'btn sm', onclick: () => { tab = tab === 'edit' ? 'view' : 'edit'; if (tab === 'view') { UI.kd(prev, ta.value); } ta.hidden = tab === 'view'; prev.hidden = tab === 'edit'; tog.textContent = tab === 'view' ? 'Back to writing' : 'Preview'; } }, 'Preview');
                sec.append(h('p', { class: 'muted sm', text: (a.from ? 'Your own copy of ' + a.from + '. ' : 'Private worksheet: this is your own copy. ') + 'Only you can see it until you inbook it.' }), ta, prev, h('div', { class: 'row gap' }, tog, stat));
                Work.get(l.id, key, a.template).then((v) => { ta.value = v; ta.disabled = false; stat.textContent = 'Your own copy. Changes save by themselves.'; }).catch(() => { ta.disabled = false; stat.textContent = ''; });
                savers.push(save);
            }
            body.append(sec);
        }
        const mine = mineFor(l.id, it.id); const stBox = h('div', { class: 'dlstat' });
        if (it.assign) {
            if (mine) { stBox.append(h('div', { class: 'row gap wrap' }, statusTag(mine), h('small', { class: 'muted', text: 'Inbooked ' + UI.ago(mine.at) })), mine.grade ? h('p', {}, h('b', { text: 'Grade: ' }), mine.grade) : null, mine.feedback ? h('blockquote', { class: 'dlfb' }, mine.feedback, h('small', { class: 'muted', text: ' ' + (mine.reviewed_by ? '— ' + mine.reviewed_by : '') })) : null); }
            stBox.append(note);
            body.append(h('section', { class: 'dlatsec' }, h('div', { class: 'dlath' }, ico('send'), h('b', { text: 'Inbook this assignment' })), h('p', { class: 'muted sm', text: cloud() ? 'Sends your work and what you attached to the Inbooks list. Staff can read it. You can inbook again after changes.' : 'Inbooks need a shared workspace you are signed in to.' }), stBox));
        }
        const m = UI.modal(it.title, body, { wide: true, onclose: () => { savers.forEach((s) => s()); }, footer: (close) => [can ? h('button', { class: 'btn', onclick: () => { close(); editItem(l, it); } }, ico('pencil'), ' Edit') : null, h('span', { class: 'grow' }), h('button', { class: 'btn', text: 'Close', onclick: close }), it.assign ? h('button', { class: 'btn pri', disabled: !cloud(), onclick: async () => { for (const s of savers) await s(); if (await inbook([{ l, it }], note.value.trim())) { close(); FB.emit('settings'); } } }, ico('send'), mine ? ' Inbook again' : ' Inbook') : null] });
        const away = () => m.close(); root.addEventListener('hashchange', away, { once: true });   // moving to another screen closes the big view
        return m;
    }

    // ---------- Inbooks: staff read everything, everyone else sees their own ----------
    function inbooksView() {
        const el = h('div', { class: 'screen dlscreen' }); let filter = 'submitted', q = '', data = null;
        const draw = () => {
            el.textContent = '';
            el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: 'Inbooks' }), h('p', { class: 'muted', text: data && data.staff ? 'Work people sent in. Only staff can read all of it.' : 'Work you sent in, and what the staff said about it.' })), h('button', { class: 'btn', onclick: () => go('#/docslist') }, ico('graduation-cap'), ' Docslist')));
            if (!cloud()) { el.append(h('div', { class: 'empty' }, lan(90), h('p', { text: 'Inbooks live in a shared workspace.' }), h('p', { class: 'muted', text: 'Sign in to a cloud workspace. Work kept only on this device cannot be sent to staff.' }))); return; }
            if (!data) { el.append(h('p', { class: 'muted pad', text: 'Loading…' })); return; }
            const staff = data.staff; const rows = data.inbooks.filter((b) => (filter === 'all' || b.status === filter) && (!q || (b.title + ' ' + b.display + ' ' + b.username + ' ' + b.list_title).toLowerCase().includes(q)));
            const count = (s) => data.inbooks.filter((b) => b.status === s).length;
            const tabs = h('div', { class: 'sp-tabs dltabs', role: 'tablist' }, [['submitted', 'To review (' + count('submitted') + ')'], ['returned', 'Returned (' + count('returned') + ')'], ['done', 'Done (' + count('done') + ')'], ['all', 'All (' + data.inbooks.length + ')']].map(([k, t]) => h('button', { class: filter === k ? 'on' : '', role: 'tab', 'aria-selected': String(filter === k), onclick: () => { filter = k; draw(); } }, t)));
            el.append(tabs, h('input', { class: 'inp dlsearch', type: 'search', placeholder: 'Search by person or title', 'aria-label': 'Search inbooks', value: q, oninput: (e) => { q = e.target.value.toLowerCase(); const pos = e.target.selectionStart; draw(); const n = el.querySelector('.dlsearch'); n.focus(); n.setSelectionRange(pos, pos); } }));
            if (!rows.length) { el.append(h('p', { class: 'muted pad', text: staff ? 'Nothing here.' : 'You have not inbooked anything here yet.' })); return; }
            el.append(h('div', { class: 'ftable dlibt' }, rows.map((b) => h('button', { class: 'dlibrow', onclick: () => openInbook(b, staff, () => reload()) }, h('span', { class: 'dlibn' }, h('b', { text: b.title }), h('small', { class: 'muted', text: (staff ? b.display + ' · ' : '') + b.list_title })), statusTag(b), b.grade ? h('span', { class: 'tagc c-gray', text: b.grade }) : null, h('small', { class: 'muted', text: UI.ago(b.at) })))));
        };
        const reload = async () => { try { data = await loadInbooks(); } catch (e) { UI.toast(e.message || 'Could not load Inbooks.', { bad: true }); data = { staff: false, inbooks: [] }; } draw(); };
        draw(); if (cloud()) reload();
        return el;
    }
    async function openInbook(b, staff, done) {
        let full; try { full = (await C().api(API('/inbooks/' + b.id), 'GET')).inbook; } catch (e) { UI.toast(e.message || 'Could not open that.', { bad: true }); return; }
        const fb = h('textarea', { class: 'inp', rows: 3, placeholder: 'Feedback for ' + b.display, 'aria-label': 'Feedback' }); fb.value = full.feedback || ''; const gr = h('input', { class: 'inp', placeholder: 'Grade or mark (optional)', value: full.grade || '', 'aria-label': 'Grade' });
        const body = h('div', { class: 'dlbig' }, h('div', { class: 'dlbh' }, statusTag(full), h('small', { class: 'muted', text: b.display + ' (@' + b.username + ') · ' + b.list_title + ' · ' + UI.ago(full.at) })), full.note ? h('blockquote', { class: 'dlfb', text: full.note }) : null, UI.kd(h('div', { class: 'dltext pbody' }), full.content || ''),
            staff ? h('section', { class: 'dlatsec' }, h('div', { class: 'dlath' }, ico('message-square'), h('b', { text: 'Review' })), fb, gr) : (full.feedback || full.grade ? h('section', { class: 'dlatsec' }, h('div', { class: 'dlath' }, ico('message-square'), h('b', { text: 'From the staff' })), full.grade ? h('p', {}, h('b', { text: 'Grade: ' }), full.grade) : null, full.feedback ? h('p', { text: full.feedback }) : null) : null));
        const send = async (status, close) => { try { await C().api(API('/inbooks/' + b.id), 'PATCH', { status, feedback: fb.value, grade: gr.value }); UI.toast(status === 'returned' ? 'Returned with feedback!' : 'Marked as done!'); close(); done(); } catch (e) { UI.toast(e.message, { bad: true }); } };
        UI.modal(b.title, body, { wide: true, footer: (close) => [h('button', { class: 'btn', onclick: () => UI.download(b.title.replace(/[\\/:*?"<>|]+/g, '-') + ' - ' + b.username + '.md', full.content || '') }, ico('download'), ' Download'), !staff && full.status === 'submitted' ? h('button', { class: 'btn danger', onclick: async () => { try { await C().api(API('/inbooks/' + b.id), 'DELETE'); UI.toast('Taken back!'); close(); done(); } catch (e) { UI.toast(e.message, { bad: true }); } } }, 'Take back') : null, h('span', { class: 'grow' }), h('button', { class: 'btn', text: 'Close', onclick: close }), staff ? h('button', { class: 'btn', onclick: () => send('returned', close) }, 'Return with feedback') : null, staff ? h('button', { class: 'btn pri', onclick: () => send('done', close) }, ico('check'), ' Mark done') : null] });
    }

    // ---------- routes and the sidebar ----------
    const view = () => { const m = /^#\/docslist\/([\w.-]+)/.exec(location.hash || ''); return m ? listView(m[1]) : homeView(); };
    UI.extraRoutes = Object.assign(UI.extraRoutes || {}, { docslist: view, inbooks: inbooksView });
    UI.extraTitles = Object.assign(UI.extraTitles || {}, { docslist: 'Docslist', inbooks: 'Inbooks' });
    const prevNav = UI.moreNav;
    UI.moreNav = function (navBtn) {
        const base = prevNav ? prevNav(navBtn) : [];
        return (Array.isArray(base) ? base : [base]).concat([navBtn('graduation-cap', 'Docslist', '#/docslist', 'docslist'), navBtn('inbox', 'Inbooks', '#/inbooks', 'inbooks', h('small', { class: 'dlbadge', hidden: !staffCount, text: staffCount ? String(staffCount) : '' }))]);
    };
    FB.subscribe((k) => { if (k === 'members' && cloud() && !mineCache) loadInbooks().catch(() => {}); });
    FB.docslist = { lists, itemsOf, inbook, Work };
})(typeof window !== 'undefined' ? window : globalThis);
