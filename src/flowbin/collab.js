/* Flowbin collaboration screens (Unlicense / CC0): who is here, the team and its agents, activity, mentions and comments. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico; const C = () => FB.cloud;
    const initial = (n) => String(n || '?').trim()[0].toUpperCase();
    const COLORS = ['#6fd42f', '#ffffff', '#9aa0a6', '#e0b340', '#8be84e', '#c4c4c4'];
    const colorOf = (s) => { let x = 0; for (const c of String(s)) x = (x * 31 + c.charCodeAt(0)) >>> 0; return COLORS[x % COLORS.length]; };
    UI.avatar = (name, o) => { o = o || {}; return h('span', { class: 'av' + (o.agent ? ' agent' : '') + (o.sm ? ' sm' : ''), title: name + (o.agent ? ' (agent)' : ''), style: o.agent ? '' : '--avc:' + colorOf(name) }, o.agent ? ico('bot') : initial(name)); };
    const nameOfKey = (key, a) => a.title || (key[0] === 'p' ? 'a page' : key[0] === 'r' ? 'a row' : key[0] === 'f' ? 'a file' : key[0] === 'c' ? 'a comment' : 'an item');
    function openKey(key) {
        const parts = key.split(':');
        if (parts[0] === 'p' && FB.get(parts[1])) UI.go('#/p/' + parts[1]);
        else if (parts[0] === 'r' && FB.get(parts[1])) UI.go('#/p/' + parts[1]);
        else if (parts[0] === 'c') { const c = (FB.ws().comments || {})[parts[1]]; if (c && FB.get(c.page)) UI.go('#/p/' + c.page); }
        else if (parts[0] === 'f') UI.go('#/files'); else if (parts[0] === 'w') UI.go('#/workflows');
    }

    // ---------- who is on this page ----------
    UI.faces = function (pageId) {
        const box = h('span', { class: 'faces', 'aria-label': 'People and agents on this page' });
        const draw = () => {
            box.textContent = ''; if (C().mode !== 'cloud') return;
            const here = C().others(pageId); const seen = new Set();
            for (const p of here) { if (seen.has(p.id)) continue; seen.add(p.id); const editing = here.some((x) => x.id === p.id && x.editing); box.append(h('span', { class: 'face' + (editing ? ' typing' : '') }, UI.avatar(p.name), editing ? h('i', { class: 'pen', title: p.name + ' is typing' }) : null));
                box.lastChild.title = p.name + (editing ? ' is editing' : ' is here'); }
            const bots = C().presence.filter((p) => p.agent && p.agent.busy && String(p.id) !== String(C().user.id)); for (const p of bots) box.append(h('span', { class: 'face typing', title: 'Flowbin AI is working for ' + p.name }, UI.avatar('AI', { agent: true }), h('i', { class: 'pen' })));
            for (const a of C().members.agents || []) if (a.last_seen && Date.now() - a.last_seen < 90000) box.append(h('span', { class: 'face typing', title: a.name + ' (agent) was active just now' }, UI.avatar(a.name, { agent: true }), h('i', { class: 'pen' })));
        };
        draw(); const off = FB.subscribe((k) => { if (!box.isConnected) { if (box._s) off(); return; } box._s = true; if (k === 'presence' || k === 'members') draw(); });
        return box;
    };

    // ---------- workspace switcher ----------
    UI.wsSwitcher = function () {
        const c = C(); if (c.mode !== 'cloud') return null;
        const sp = c.spaces.find((x) => x.id === c.wid) || {};
        return h('button', { class: 'wsbtn', title: 'Switch workspace', onclick: (e) => {
            UI.menu(e.currentTarget, c.spaces.map((s) => ({ label: s.name, icon: s.personal ? 'home' : 'users', sub: s.role, checked: s.id === c.wid, onclick: () => { if (s.id !== c.wid) c.switchTo(s.id); } })).concat([{ sep: true }, { label: 'Team and agents', icon: 'users', onclick: () => UI.go('#/team') }, { label: 'New shared workspace', icon: 'plus', onclick: async () => { const n = await UI.ask('New shared workspace', 'Name', 'Team workspace', 'Create'); if (!n || !n.trim()) return; try { const r = await c.api('/api/workspaces', 'POST', { name: n.trim() }); c.switchTo(r.id); } catch (err) { UI.toast(err.message, { bad: true }); } } }]));
        } }, h('span', { class: 'wsname', text: c.name || 'Workspace' }), h('small', { class: 'wsrole', text: c.personal ? 'Personal' : c.members.people.length + ' people' + (c.members.agents.length ? ' + ' + c.members.agents.length + ' agents' : '') }), UI.chev(false));
    };

    // ---------- activity ----------
    function sentence(a) {
        const who = a.actor_name; const verb = { created: 'created', edited: 'edited', deleted: 'deleted', trashed: 'moved to the Trash' }[a.verb] || a.verb;
        const what = { p: 'page', r: 'row', f: 'file', w: 'workflow', c: 'comment' }[a.kind] || 'item';
        return [h('b', { text: who }), ' ' + verb + ' ' + what + ' ', h('span', { class: 'at', text: nameOfKey(a.key, a) })];
    }
    UI.activityView = function () {
        const el = h('div', { class: 'screen act' }); let tab = 'all';
        const draw = () => {
            el.textContent = ''; const c = C();
            el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: 'Activity' }), h('p', { class: 'muted', text: c.mode === 'cloud' ? 'What people and agents changed in ' + c.name + ', as it happens.' : 'Sign in to a Flowbin account to see what your team and agents change.' }))),
                h('div', { class: 'vtabs' }, [['all', 'All activity'], ['mentions', 'Mentions and assignments']].map(([k, t]) => h('button', { class: 'vtab' + (tab === k ? ' on' : ''), onclick: () => { tab = k; draw(); } }, t))));
            if (c.mode !== 'cloud') { el.append(h('div', { class: 'empty' }, h('img', { class: 'bunmark', src: 'brand/assets/bun-orange.svg', width: 84, height: 69, alt: 'Bun' }), h('p', { text: 'Activity appears here in a shared workspace.' }))); return; }
            const list = h('div', { class: 'ftable acts' }); el.append(list);
            if (tab === 'all') {
                if (!c.activity.length) list.append(h('p', { class: 'muted pad', text: 'Nothing has changed yet.' }));
                for (const a of c.activity) list.append(h('button', { class: 'actrow', onclick: () => openKey(a.key) }, UI.avatar(a.actor_name, { agent: a.actor_kind === 'agent' }), h('span', { class: 'sent' }, sentence(a)), a.actor_kind === 'agent' ? h('span', { class: 'tagc c-green', text: 'agent' }) : null, h('small', { class: 'muted', text: UI.ago(a.at) })));
            } else {
                list.append(h('p', { class: 'muted pad', text: 'Loading...' }));
                c.api('/api/inbox').then((r) => { list.textContent = ''; if (!r.items.length) list.append(h('p', { class: 'muted pad', text: 'No one has mentioned you or assigned you anything.' })); for (const i of r.items) list.append(h('button', { class: 'actrow' + (i.read ? '' : ' unread'), onclick: () => { if (i.space_id !== c.wid) c.switchTo(i.space_id); else openKey(i.ref || ''); } }, UI.avatar(i.from_name), h('span', { class: 'sent' }, h('b', { text: i.from_name }), i.kind === 'assigned' ? ' assigned you a task: ' : i.kind === 'review' ? ' on review: ' : ' mentioned you: ', h('span', { class: 'at', text: i.title || i.text })), h('small', { class: 'muted', text: i.space_name + ' · ' + UI.ago(i.at) }))); c.api('/api/inbox/read', 'POST', {}).catch(() => {}); }).catch((e) => { list.textContent = e.message; });
            }
        };
        draw(); c0(el, draw); C().markSeen(); return el;
    };
    function c0(el, draw) { const off = FB.subscribe((k) => { if (!el.isConnected) { if (el._s) off(); return; } el._s = true; if (k === 'activity') { C().markSeen(); draw(); } }); }

    // ---------- the team: people, invites, agents ----------
    function connectHelp(token, name) {
        const origin = location.origin; const cmd = 'claude mcp add --transport http flowbin ' + origin + '/mcp --header "Authorization: Bearer ' + token + '"';
        const cfg = JSON.stringify({ mcpServers: { flowbin: { type: 'http', url: origin + '/mcp', headers: { Authorization: 'Bearer ' + token } } } }, null, 2);
        const curl = 'curl -s ' + origin + '/api/agent/tool \\\n  -H "Authorization: Bearer ' + token + '" -H "content-type: application/json" \\\n  -d \'{"name":"get_overview","input":{}}\'';
        const code = (t) => h('pre', { class: 'code', text: t });
        return h('div', { class: 'form' }, h('p', { class: 'mtext', text: 'Copy this token now. For safety it is shown only once.' }), h('div', { class: 'recbox', text: token }),
            h('h4', { text: 'Claude Code (MCP)' }), code(cmd), h('h4', { text: 'Any MCP client' }), code(cfg), h('h4', { text: 'Plain HTTP' }), code(curl),
            h('p', { class: 'muted sm', text: name + ' appears in the team list, in presence and in the activity feed, and can be @mentioned in comments. Start it with the get_inbox tool to see what people asked.' }));
    }
    UI.teamView = function () {
        const el = h('div', { class: 'screen team' });
        const draw = async () => {
            const c = C(); el.textContent = '';
            if (c.mode !== 'cloud') { el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: 'Team' }), h('p', { class: 'muted', text: 'Shared workspaces need a Flowbin account.' }))), h('a', { class: 'btn pri', href: 'https://flowbin.radii-office.com/app' }, 'Sign in at flowbin.radii-office.com')); return; }
            const sp = c.spaces.find((x) => x.id === c.wid) || {}; const owner = c.role === 'owner';
            el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: c.name }), h('p', { class: 'muted', text: (c.personal ? 'Your personal workspace' : 'Shared workspace') + ' · you are ' + (owner ? 'the owner' : c.role === 'editor' ? 'an editor' : c.role === 'commenter' ? 'a commenter' : 'a viewer') })),
                owner && !c.personal ? h('button', { class: 'btn', onclick: async () => { const n = await UI.ask('Rename workspace', 'Name', c.name); if (n && n.trim()) { await c.api('/api/w/' + c.wid, 'PATCH', { name: n.trim() }); c.name = n.trim(); c.switchTo(c.wid); } } }, ico('pencil'), 'Rename') : null));
            // people
            const people = h('section', { class: 'card' }, h('h3', { text: 'People' }));
            for (const p of c.members.people) people.append(h('div', { class: 'prow' }, UI.avatar(p.display), h('span', { class: 'pn' }, h('b', { text: p.display }), h('small', { text: '@' + p.username })),
                owner && p.role !== 'owner' ? h('label', { class: 'checkrow sm', title: 'Staff can read everything sent to Inbooks in Docslist' }, Object.assign(h('input', { type: 'checkbox', 'aria-label': p.display + ' is staff', onchange: async (e) => { await c.api('/api/w/' + c.wid + '/members/' + p.id, 'PATCH', { staff: e.target.checked }); } }), { checked: !!p.staff }), h('span', { text: 'Staff' })) : (p.staff || p.role === 'owner' ? h('span', { class: 'tagc c-blue', text: 'staff' }) : null),
                owner && p.role !== 'owner' ? h('select', { class: 'sel sm', 'aria-label': 'Role of ' + p.display, onchange: async (e) => { await c.api('/api/w/' + c.wid + '/members/' + p.id, 'PATCH', { role: e.target.value }); draw(); } }, [['editor', 'Can edit'], ['commenter', 'Can comment'], ['viewer', 'Can view']].map(([k, t]) => h('option', { value: k, selected: p.role === k, text: t }))) : h('span', { class: 'tagc ' + (p.role === 'owner' ? 'c-green' : 'c-gray'), text: p.role }),
                (owner && p.role !== 'owner') || (String(p.id) === String(c.user.id) && p.role !== 'owner') ? h('button', { class: 'ibtn', title: String(p.id) === String(c.user.id) ? 'Leave' : 'Remove', 'aria-label': 'Remove ' + p.display, onclick: async () => { if (!(await UI.confirm(String(p.id) === String(c.user.id) ? 'Leave this workspace?' : 'Remove ' + p.display + '?', 'They will lose access to this workspace.', 'Remove', true))) return; await c.api('/api/w/' + c.wid + '/members/' + p.id, 'DELETE'); if (String(p.id) === String(c.user.id)) location.href = location.pathname; else draw(); } }, ico('x')) : null));
            if (owner) {
                const un = h('input', { class: 'inp sm', placeholder: 'Add by username', 'aria-label': 'Add by username' });
                people.append(h('div', { class: 'row gap wrap addp' }, un, h('button', { class: 'btn sm', onclick: async () => { try { await c.api('/api/w/' + c.wid + '/members', 'POST', { username: un.value, role: 'editor' }); un.value = ''; draw(); } catch (e) { UI.toast(e.message, { bad: true }); } } }, ico('plus'), 'Add'), h('span', { class: 'grow' }), h('button', { class: 'btn sm pri', onclick: () => inviteDialog(draw) }, ico('link'), 'Invite link')));
                try { const inv = (await c.api('/api/w/' + c.wid + '/invites')).invites; for (const i of inv) people.append(h('div', { class: 'prow inv' }, ico('link'), h('span', { class: 'pn' }, h('b', { text: 'Invite link (' + i.role + ')' }), h('small', { text: 'expires ' + new Date(i.expires).toLocaleDateString() })), h('button', { class: 'btn sm', onclick: () => { copy(location.origin + '/app?join=' + i.code); } }, 'Copy link'), h('button', { class: 'ibtn', title: 'Revoke', 'aria-label': 'Revoke invite', onclick: async () => { await c.api('/api/w/' + c.wid + '/invites/' + i.code, 'DELETE'); draw(); } }, ico('x')))); } catch (e) { /* none */ }
            }
            el.append(people);
            // agents
            const agents = h('section', { class: 'card' }, h('h3', { text: 'Agents' }), h('p', { class: 'muted sm', text: 'Agents are collaborators that are not people: Claude Code, scripts and any MCP client. They get their own name, read and write the same pages and databases, show up in presence and the activity feed, and can be @mentioned or assigned tasks. The built-in Flowbin AI works for whoever is using it.' }));
            if (!c.members.agents.length) agents.append(h('p', { class: 'muted sm', text: 'No outside agents yet.' }));
            for (const a of c.members.agents) agents.append(h('div', { class: 'prow' }, UI.avatar(a.name, { agent: true }), h('span', { class: 'pn' }, h('b', { text: a.name }), h('small', { text: '@' + a.slug + ' · ' + (a.last_seen ? 'active ' + UI.ago(a.last_seen) : 'never connected') })), h('span', { class: 'tagc c-gray', text: a.role === 'viewer' ? 'read only' : 'can edit' }), owner ? h('button', { class: 'ibtn', title: 'Remove agent', 'aria-label': 'Remove ' + a.name, onclick: async () => { if (await UI.confirm('Remove ' + a.name + '?', 'Its token stops working immediately.', 'Remove', true)) { await c.api('/api/w/' + c.wid + '/agents/' + a.id, 'DELETE'); draw(); } } }, ico('x')) : null));
            if (owner) agents.append(h('div', { class: 'row gap' }, h('button', { class: 'btn pri', onclick: () => agentDialog(draw) }, ico('bot'), 'Add an agent')));
            el.append(agents);
            if (UI.teamsCard) el.append(UI.teamsCard(draw));
            if (owner && !c.personal) el.append(h('section', { class: 'card' }, h('h3', { text: 'Danger zone' }), h('button', { class: 'btn danger', onclick: async () => { if (!(await UI.confirm('Delete "' + c.name + '"?', 'Every page, database, file and comment in it is deleted for everyone. This cannot be undone.', 'Delete workspace', true))) return; await c.api('/api/w/' + c.wid, 'DELETE'); try { localStorage.removeItem('flowbin_last_u' + c.user.id); localStorage.removeItem('flowbin_ws_' + c.wid); } catch (e) { /* fine */ } location.href = location.pathname; } }, ico('trash'), 'Delete this workspace')));
        };
        draw().catch((e) => { el.append(h('p', { class: 'bad', text: e.message })); });
        const off = FB.subscribe((k) => { if (!el.isConnected) { if (el._s) off(); return; } el._s = true; if (k === 'members') { clearTimeout(el._t); el._t = setTimeout(() => { if (el.isConnected) draw().catch(() => {}); }, 120); } });
        return el;
    };
    const copy = (t) => { try { navigator.clipboard.writeText(t); UI.toast('Copied.'); } catch (e) { UI.toast('Could not copy.', { bad: true }); } };
    function inviteDialog(done) {
        const role = h('select', { class: 'sel', 'aria-label': 'Role' }, [['editor', 'Can edit'], ['commenter', 'Can comment'], ['viewer', 'Can view']].map(([k, t]) => h('option', { value: k, text: t })));
        UI.modal('Invite people', h('div', { class: 'form' }, h('p', { class: 'mtext', text: 'Anyone with the link who signs in or creates an account joins this workspace. The link works for 7 days.' }), role), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Create link', onclick: async () => { try { const r = await C().api('/api/w/' + C().wid + '/invites', 'POST', { role: role.value }); close(); const link = location.origin + '/app?join=' + r.code; UI.modal('Invite link', h('div', { class: 'form' }, h('div', { class: 'recbox sm', text: link })), { footer: (c2) => [h('button', { class: 'btn', onclick: () => copy(link) }, 'Copy link'), h('button', { class: 'btn pri', text: 'Done', onclick: () => { c2(); done(); } })] }); } catch (e) { UI.toast(e.message, { bad: true }); } } })] });
    }
    function agentDialog(done) {
        const name = h('input', { class: 'inp', placeholder: 'Agent name, for example Atlas', 'aria-label': 'Agent name', maxlength: 30 }); const role = h('select', { class: 'sel', 'aria-label': 'Access' }, [['editor', 'Can read and edit'], ['viewer', 'Read only']].map(([k, t]) => h('option', { value: k, text: t })));
        UI.modal('Add an agent', h('div', { class: 'form' }, h('p', { class: 'mtext', text: 'Give the agent a name people will recognize. You get a token for it to connect with.' }), name, role), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Create agent', onclick: async () => { try { const r = await C().api('/api/w/' + C().wid + '/agents', 'POST', { name: name.value, role: role.value }); close(); UI.modal(r.name + ' is ready', connectHelp(r.token, r.name), { wide: true, footer: (c2) => [h('button', { class: 'btn', onclick: () => copy(r.token) }, 'Copy token'), h('button', { class: 'btn pri', text: 'Done', onclick: () => { c2(); done(); } })] }); } catch (e) { UI.toast(e.message, { bad: true }); } } })] });
    }

    // ---------- comments on a page ----------
    UI.commentsPanel = function (pageId) {
        const box = h('section', { class: 'comments' });
        const draw = () => {
            const cs = FB.commentsOf(pageId); const c = C(); const names = [];
            if (c.mode === 'cloud') { for (const p of c.members.people) names.push([p.username, p.display, false]); for (const a of c.members.agents) names.push([a.slug, a.name, true]); for (const t of (FB.settings().teams || [])) names.push([t.slug || t.name.toLowerCase().replace(/[^a-z0-9._-]+/g, '-'), t.name + ' (team)', false]); }
            box.textContent = ''; const keep = box._draft || '';
            box.append(h('h4', {}, 'Comments' + (cs.length ? ' (' + cs.length + ')' : '')));
            for (const cm of cs) box.append(h('div', { class: 'cm' + (cm.resolved ? ' done' : '') }, UI.avatar(cm.by.n, { agent: cm.by.k === 'agent', sm: true }), h('div', { class: 'cmb' }, h('div', { class: 'cmh' }, h('b', { text: cm.by.n }), cm.by.k === 'agent' ? h('span', { class: 'tagc c-green', text: 'agent' }) : null, h('small', { class: 'muted', text: UI.ago(cm.at) })), h('div', { class: 'cmt' }, mentionize(cm.text)), UI.reactBar ? UI.reactBar(cm) : null, h('div', { class: 'cma' }, h('button', { class: 'tlink', onclick: () => { FB.setComment(cm.id, { resolved: !cm.resolved }); } }, cm.resolved ? 'Reopen' : 'Resolve'), (!c.user || cm.by.n === (c.user && c.user.display) || c.role === 'owner') ? h('button', { class: 'tlink', onclick: () => FB.deleteComment(cm.id) }, 'Delete') : null))));
            if (c.canComment && !c.canComment()) return;
            const ta = h('textarea', { class: 'inp cmin', rows: 2, placeholder: names.length ? 'Write a comment. Type @ to mention a person or an agent.' : 'Write a comment', 'aria-label': 'New comment' }); ta.value = keep;
            const pop = h('div', { class: 'menu mention', style: 'display:none' }); let sel = 0, opts = [];
            const send = () => { const t = ta.value.trim(); if (!t) return; try { FB.addComment({ page: pageId, text: t, by: { k: 'user', n: (c.user && c.user.display) || 'You' } }); ta.value = ''; box._draft = ''; } catch (e) { UI.toast(e.message, { bad: true }); } };
            const upd = () => { const pos = ta.selectionStart; const m = /(^|\s)@([\w.-]*)$/.exec(ta.value.slice(0, pos)); box._draft = ta.value; if (!m || !names.length) { pop.style.display = 'none'; return; } const q = m[2].toLowerCase(); opts = names.filter((n) => n[0].includes(q) || n[1].toLowerCase().includes(q)).slice(0, 6); if (!opts.length) { pop.style.display = 'none'; return; } sel = Math.min(sel, opts.length - 1); pop.style.display = ''; pop.textContent = ''; opts.forEach((o, i) => pop.append(h('button', { class: 'mitem' + (i === sel ? ' on' : ''), onmousedown: (e) => { e.preventDefault(); pick(i); } }, UI.avatar(o[1], { agent: o[2], sm: true }), h('span', { text: o[1] }), h('small', { text: '@' + o[0] })))); };
            const pick = (i) => { const o = opts[i]; const pos = ta.selectionStart; const before = ta.value.slice(0, pos).replace(/@[\w.-]*$/, '@' + o[0] + ' '); ta.value = before + ta.value.slice(pos); ta.setSelectionRange(before.length, before.length); pop.style.display = 'none'; ta.focus(); box._draft = ta.value; };
            ta.addEventListener('input', upd); ta.addEventListener('keydown', (e) => { if (pop.style.display !== 'none') { if (e.key === 'ArrowDown') { e.preventDefault(); sel = (sel + 1) % opts.length; upd(); return; } if (e.key === 'ArrowUp') { e.preventDefault(); sel = (sel + opts.length - 1) % opts.length; upd(); return; } if (e.key === 'Enter' || e.key === 'Tab') { e.preventDefault(); pick(sel); return; } if (e.key === 'Escape') { pop.style.display = 'none'; return; } } if (e.key === 'Enter' && (e.ctrlKey || e.metaKey)) { e.preventDefault(); send(); } });
            box.append(h('div', { class: 'cmnew' }, ta, pop, h('div', { class: 'row gap end' }, h('small', { class: 'muted', text: 'Ctrl+Enter to send' }), h('button', { class: 'btn sm pri', onclick: send }, 'Comment'))));
        };
        const mentionize = (t) => { const f = document.createDocumentFragment(); String(t).split(/(@[\w.-]+)/).forEach((s) => f.append(/^@[\w.-]+$/.test(s) ? h('span', { class: 'mention-chip', text: s }) : document.createTextNode(s))); return f; };
        draw(); const off = FB.subscribe((k, info) => { if (!box.isConnected) { if (box._s) off(); return; } box._s = true; if (k === 'comment' && (info === pageId || !info) && !box.contains(document.activeElement)) draw(); else if (k === 'comment' && info === pageId) { const n = FB.commentsOf(pageId).length; if (n !== box._n) { /* someone else commented while I type: keep my draft */ const a = box.querySelector('.cmin'); box._draft = a ? a.value : ''; draw(); } } box._n = FB.commentsOf(pageId).length; });
        box._n = FB.commentsOf(pageId).length; return box;
    };
})(typeof window !== 'undefined' ? window : globalThis);
