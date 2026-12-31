/* Flowbin (Unlicense / CC0): the app shell, the sidebar, the screens and the page editor. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico;
    let main, side, route = { v: 'home' }, editing = {}, expanded = new Set();
    try { expanded = new Set(JSON.parse(localStorage.getItem('flowbin_open') || '[]')); } catch (e) { /* fine */ }
    const saveOpen = () => { try { localStorage.setItem('flowbin_open', JSON.stringify([...expanded])); } catch (e) { /* fine */ } };

    // ---------- routing ----------
    function parse() {
        const m = /^#\/([a-z]*)\/?([^?]*)/.exec(location.hash || '');
        if (!m || !m[1]) return { v: 'home' };
        if (m[1] === 'p' && FB.get(m[2])) return { v: 'page', id: m[2] };
        if (m[1] === 'tag' && m[2]) return { v: 'tag', id: m[2] };
        if (['tasks', 'workflows', 'files', 'trash', 'settings', 'activity', 'team', 'graph'].includes(m[1]) || (UI.extraRoutes && UI.extraRoutes[m[1]])) return { v: m[1] };
        return { v: 'home' };
    }
    const go = (hash) => { if (location.hash === hash) show(); else location.hash = hash; };
    UI.go = go;
    function show() {
        route = parse(); UI.closeMenu();
        if (route.v === 'tasks') { const t = FB.ensureTasks(); route = { v: 'page', id: t.id }; if (location.hash !== '#/p/' + t.id) { history.replaceState(null, '', '#/p/' + t.id); } }
        main.textContent = ''; main.scrollTop = 0;
        const views = { home: homeView, page: pageView, workflows: () => UI.workflowsView(), files: filesView, trash: trashView, settings: settingsView, activity: () => UI.activityView(), team: () => UI.teamView(), graph: () => UI.graphView(), tag: () => UI.tagView(decodeURIComponent(route.id)) }; if (UI.extraRoutes) Object.assign(views, UI.extraRoutes);
        main.append(views[route.v]());
        drawSide(); FB.cloud.setPage(route.v === 'page' ? route.id : null); if (route.v !== 'page' || !editing[route.id]) FB.cloud.setEditing(false);
        document.title = (route.v === 'page' ? FB.get(route.id).title + ' · ' : route.v === 'home' ? '' : ((UI.extraTitles && UI.extraTitles[route.v]) || route.v[0].toUpperCase() + route.v.slice(1)) + ' · ') + 'Flowbin';
        document.body.classList.remove('sideopen');
    }

    // ---------- sidebar ----------
    function navBtn(icon, label, hash, key, extra) { const on = (key === 'home' && route.v === 'home') || route.v === key; return h('a', { class: 'nav' + (on ? ' on' : ''), href: hash, 'aria-current': on ? 'page' : null }, ico(icon), h('span', { text: label }), extra || null); }
    function newMenu(anchor, parent) {
        UI.menu(anchor, [
            { label: 'New Pally design', icon: 'palette', onclick: () => UI.newDesign(parent, go) },
            { label: 'New chat room', icon: 'message-square', onclick: () => { if (parent) { expanded.add(parent); saveOpen(); } UI.newRoom(parent, go); } },
            { label: 'New whiteboard', icon: 'pen', onclick: () => { if (parent) { expanded.add(parent); saveOpen(); } UI.newBoard(parent, go); } },
            { label: 'New page', icon: 'file-plus', onclick: () => { const p = FB.createPage({ parent }); editing[p.id] = true; if (parent) { expanded.add(parent); saveOpen(); } go('#/p/' + p.id); } },
            { label: 'New database', icon: 'table', onclick: () => { const d = FB.createDatabase({ parent, title: 'Untitled database', properties: [{ name: 'Status', type: 'status' }, { name: 'Date', type: 'date' }] }); if (parent) { expanded.add(parent); saveOpen(); } go('#/p/' + d.id); } },
            { label: 'Import files...', icon: 'upload', onclick: () => UI.importDialog(parent) },
            { label: 'Browse all templates...', icon: 'layout-grid', onclick: () => UI.templateGallery(parent) },
            { sep: true }, { header: 'Quick templates' }
        ].concat(FB.TEMPLATES.slice(0, 8).map((t) => ({ label: t.name, icon: t.icon, sub: '', onclick: () => { const p = t.make(parent); if (parent) { expanded.add(parent); saveOpen(); } if (p.type === 'page') editing[p.id] = true; go('#/p/' + p.id); } }))));
    }
    function rowMenu(anchor, p) {
        UI.menu(anchor, [
            { label: p.favorite ? 'Remove from favorites' : 'Add to favorites', icon: 'star', onclick: () => FB.updatePage(p.id, { favorite: !p.favorite }) },
            { label: 'Rename', icon: 'pencil', onclick: async () => { const n = await UI.ask('Rename', 'Title', p.title); if (n != null && n.trim()) FB.updatePage(p.id, { title: n.trim() }); } },
            { label: 'Add a sub-page', icon: 'plus', onclick: (e) => newMenu(anchor, p.id) },
            { label: 'Duplicate', icon: 'copy', onclick: () => { const n = FB.duplicate(p.id); if (n) go('#/p/' + n.id); } },
            { label: 'Move to top level', icon: 'arrow-up', disabled: !p.parent, onclick: () => FB.movePage(p.id, null) },
            { sep: true }, { label: 'Move to Trash', icon: 'trash', danger: true, onclick: () => { FB.trashPage(p.id); UI.toast('Moved to the Trash.', { action: ['Undo', () => FB.restorePage(p.id)] }); if (route.v === 'page' && (route.id === p.id || FB.pathOf(route.id).some((x) => x.id === p.id))) go('#/'); } }
        ]);
    }
    let drag = null;
    function treeRow(p, depth) {
        const kids = FB.children(p.id); const open = expanded.has(p.id); const on = route.v === 'page' && route.id === p.id;
        const row = h('div', { class: 'trow' + (on ? ' on' : ''), style: '--d:' + depth, draggable: 'true', 'data-id': p.id, role: 'treeitem', 'aria-expanded': kids.length ? String(open) : null },
            h('button', { class: 'tchev' + (kids.length ? '' : ' none'), tabindex: -1, 'aria-label': open ? 'Collapse' : 'Expand', onclick: (e) => { e.preventDefault(); e.stopPropagation(); if (open) expanded.delete(p.id); else expanded.add(p.id); saveOpen(); drawSide(); } }, UI.chev(open)),
            h('a', { class: 'tlink2', href: '#/p/' + p.id }, UI.pageIcon(p), h('span', { class: 'tt', text: p.title || 'Untitled' }), (p.type === 'chat' && UI.chatUnread && UI.chatUnread(p.id) && !(route.v === 'page' && route.id === p.id)) ? h('span', { class: 'unreadpill', text: String(Math.min(99, UI.chatUnread(p.id))) }) : null),
            h('button', { class: 'ibtn tbtn', title: 'Add inside', 'aria-label': 'Add inside ' + p.title, onclick: (e) => { e.stopPropagation(); newMenu(e.currentTarget, p.id); } }, ico('plus')),
            h('button', { class: 'ibtn tbtn', title: 'More', 'aria-label': 'More for ' + p.title, onclick: (e) => { e.stopPropagation(); rowMenu(e.currentTarget, p); } }, ico('ellipsis')));
        row.addEventListener('contextmenu', (e) => { e.preventDefault(); rowMenu({ x: e.clientX, y: e.clientY }, p); });
        row.addEventListener('dragstart', (e) => { drag = p.id; e.dataTransfer.effectAllowed = 'move'; e.dataTransfer.setData('text/plain', p.id); row.classList.add('dragging'); });
        row.addEventListener('dragend', () => { drag = null; row.classList.remove('dragging'); side.querySelectorAll('.dropb,.dropa,.dropi').forEach((x) => x.classList.remove('dropb', 'dropa', 'dropi')); });
        row.addEventListener('dragover', (e) => { if (!drag || drag === p.id) return; e.preventDefault(); const r = row.getBoundingClientRect(); const y = (e.clientY - r.top) / r.height; row.classList.toggle('dropb', y < 0.25); row.classList.toggle('dropa', y > 0.75); row.classList.toggle('dropi', y >= 0.25 && y <= 0.75); });
        row.addEventListener('dragleave', () => row.classList.remove('dropb', 'dropa', 'dropi'));
        row.addEventListener('drop', (e) => {
            e.preventDefault(); const id = drag; row.classList.remove('dropb', 'dropa', 'dropi'); if (!id || id === p.id) return;
            const r = row.getBoundingClientRect(); const y = (e.clientY - r.top) / r.height;
            try { if (y < 0.25 || y > 0.75) { const sibs = FB.children(p.parent).filter((x) => x.id !== id); const at = sibs.findIndex((x) => x.id === p.id) + (y > 0.75 ? 1 : 0); FB.movePage(id, p.parent, at); } else { FB.movePage(id, p.id); expanded.add(p.id); saveOpen(); } } catch (err) { UI.toast(err.message, { bad: true }); }
        });
        return h('div', { class: 'tnode' }, row, open && kids.length ? h('div', { class: 'tkids', role: 'group' }, kids.map((k) => treeRow(k, depth + 1))) : null);
    }
    function drawSide() {
        if (!side) return;
        const favs = Object.values(FB.pages()).filter((p) => p.favorite && !p.trashed);
        const top = FB.children(null); const trashed = Object.values(FB.pages()).filter((p) => p.trashed).length;
        const keep = side.querySelector('.sidescroll'); const st = keep ? keep.scrollTop : 0;
        side.textContent = '';
        side.append(
            h('div', { class: 'brand' }, h('img', { class: 'lg lg-dark', src: 'logo-white.svg', width: 30, height: 23, alt: '' }), h('img', { class: 'lg lg-light', src: 'logo-black.svg', width: 30, height: 23, alt: '' }), h('b', { text: 'Flowbin' }), h('span', { class: 'grow' }), h('button', { class: 'ibtn', title: 'Hide the sidebar', 'aria-label': 'Hide the sidebar', onclick: () => document.body.classList.toggle('sidehid') }, ico('panel-left'))),
            UI.wsSwitcher() || document.createComment(''),
            h('div', { class: 'sidescroll' },
                h('div', { class: 'navs' },
                h('button', { class: 'nav srch', onclick: () => UI.palette() }, ico('search'), h('span', { text: 'Search' }), h('kbd', { text: 'Ctrl K' })),
                navBtn('home', 'Overview', '#/', 'home'),
                UI.moreNav ? UI.moreNav(navBtn) : null,
                navBtn('list-checks', 'Tasks', '#/tasks', 'tasks'), navBtn('workflow', 'Workflows', '#/workflows', 'workflows'), navBtn('folder', 'Files', '#/files', 'files'), navBtn('git-branch', 'Graph', '#/graph', 'graph'), h('a', { class: 'nav lib' + (route.v === 'lib' ? ' on' : ''), href: '#/lib' }, h('img', { class: 'libnav', src: 'brand/assets/lib-cyan.svg', width: 20, height: 14, alt: '' }), h('span', { text: 'Ask Lib' })),
                FB.cloud.mode === 'cloud' ? [navBtn('bell', 'Activity', '#/activity', 'activity', FB.cloud.unread ? h('small', { class: 'badge', text: FB.cloud.unread > 99 ? '99+' : FB.cloud.unread }) : null), navBtn('users', 'Team', '#/team', 'team'), navBtn('list-checks', 'Reviews', '#/reviews', 'reviews', UI.reviewCount && UI.reviewCount() ? h('small', { class: 'badge', text: String(UI.reviewCount()) }) : null)] : null),
                UI.extraRoutes ? [h('div', { class: 'sect' }, h('span', { text: 'Work' })), navBtn('layout-grid', 'Spaces', '#/spaces', 'spaces'), navBtn('list', 'Everything', '#/everything', 'everything'), navBtn('user', 'My work', '#/mywork', 'mywork'), navBtn('chart-bar', 'Dashboards', '#/dash', 'dash'), navBtn('target', 'Goals', '#/goals', 'goals'), navBtn('zap', 'Sprints', '#/sprints', 'sprints'), navBtn('clock', 'Time', '#/time', 'time'), navBtn('users', 'Workload', '#/workload', 'workload')] : null,
                favs.length ? [h('div', { class: 'sect' }, h('span', { text: 'Favorites' })), favs.map((p) => h('a', { class: 'nav fav' + (route.v === 'page' && route.id === p.id ? ' on' : ''), href: '#/p/' + p.id }, UI.pageIcon(p), h('span', { text: p.title })))] : null,
                h('div', { class: 'sect' }, h('span', { text: 'Pages' }), h('button', { class: 'ibtn', title: 'New page', 'aria-label': 'New page', onclick: (e) => newMenu(e.currentTarget, null) }, ico('plus'))),
                h('div', { class: 'tree', role: 'tree' }, top.length ? top.map((p) => treeRow(p, 0)) : h('p', { class: 'muted sm pad', text: 'No pages yet. Press + to add one.' })),
                FB.allTags().length ? [h('div', { class: 'sect' }, h('span', { text: 'Tags' })), h('div', { class: 'tagcloud' }, FB.allTags().slice(0, 14).map(([t, n]) => h('a', { class: 'tagpill' + (route.v === 'tag' && decodeURIComponent(route.id) === t ? ' on' : ''), href: '#/tag/' + encodeURIComponent(t) }, '#' + t, h('small', { text: n }))))] : null),
            h('div', { class: 'sidefoot' }, navBtn('trash', 'Trash', '#/trash', 'trash', trashed ? h('small', { class: 'badge', text: trashed }) : null), navBtn('settings', 'Settings', '#/settings', 'settings'),
                FB.cloud.mode === 'cloud' && FB.cloud.user ? h('button', { class: 'acct', onclick: (e) => acctMenu(e.currentTarget) }, h('span', { class: 'av', text: (FB.cloud.user.display || FB.cloud.user.username)[0].toUpperCase() }), h('span', { class: 'an' }, h('b', { text: FB.cloud.user.display || FB.cloud.user.username }), h('small', { text: '@' + FB.cloud.user.username })), ico('ellipsis')) : null,
                FB.cloud.pill(), UI.timerPill(), UI.trackPill ? UI.trackPill() : null));
        const ns = side.querySelector('.sidescroll'); if (ns) ns.scrollTop = st;
    }

    function acctMenu(anchor) {
        UI.menu(anchor, [{ label: 'Account settings', icon: 'settings', onclick: () => go('#/settings') }, { label: 'Sync now', icon: 'upload', onclick: () => FB.cloud.syncNow(true) }, { sep: true }, { label: 'Sign out', icon: 'x', danger: true, onclick: () => FB.cloud.signOut() }], { right: true });
    }
    function showCode(code) { const box = h('div', { class: 'recbox', text: code }); UI.modal('Your new recovery code', h('div', {}, h('p', { class: 'mtext', text: 'Save this code somewhere safe. It replaces the old one and is shown only once.' }), box), { footer: (close) => [h('button', { class: 'btn', onclick: () => { try { navigator.clipboard.writeText(code); UI.toast('Copied.'); } catch (e) { /* fine */ } } }, 'Copy'), h('button', { class: 'btn pri', text: 'Done', onclick: close })] }); }
    function accountSection(sec, row) {
        const C = FB.cloud;
        if (C.mode !== 'cloud') return sec('Account', 'You are using Flowbin without an account, so your workspace lives only in this browser.', h('div', { class: 'row gap wrap' }, h('a', { class: 'btn pri', href: 'https://flowbin.radii-office.com/app' }, 'Sign in to sync across devices'), h('span', { class: 'muted sm', text: 'Your current workspace is brought into your account the first time you sign in on that site.' })));
        const u = C.user; const nm = h('input', { class: 'inp', value: u.display, maxlength: 40, 'aria-label': 'Display name', onchange: async (e) => { try { await C.account.rename(e.target.value); UI.toast('Name saved.'); drawSide(); } catch (err) { UI.toast(err.message, { bad: true }); } } });
        const sess = h('div', { class: 'muted sm', text: 'Loading devices...' });
        C.account.sessions().then((l) => { sess.textContent = l.length + (l.length === 1 ? ' device is' : ' devices are') + ' signed in to this account.'; }).catch(() => { sess.textContent = ''; });
        return sec('Account', 'Signed in as @' + u.username + '. Your workspace syncs to your Flowbin account. Your AI key and AI chats stay on each device.',
            row('Display name', nm),
            row('Sync', h('div', { class: 'row gap' }, FB.cloud.pill(), h('button', { class: 'btn sm', onclick: () => C.syncNow(true) }, 'Sync now'))),
            row('Password', h('button', { class: 'btn sm', onclick: () => passwordDialog() }, 'Change password')),
            row('Recovery code', h('button', { class: 'btn sm', onclick: async () => { const pw = await UI.ask('Confirm your password', 'Password', '', 'Continue'); if (!pw) return; try { showCode(await C.account.recovery(pw)); } catch (err) { UI.toast(err.message, { bad: true }); } } }, 'Make a new recovery code'), 'The old code stops working'),
            row('Devices', h('div', { class: 'row gap wrap' }, sess, h('button', { class: 'btn sm', onclick: async () => { await C.account.signOutOthers(); UI.toast('Signed out everywhere else.'); show(); } }, 'Sign out other devices'))),
            h('div', { class: 'row gap wrap' }, h('button', { class: 'btn', onclick: () => C.signOut() }, 'Sign out'), h('button', { class: 'btn danger', onclick: async () => { const pw = await UI.ask('Delete your account', 'Type your password to delete everything', '', 'Delete forever'); if (!pw) return; try { await C.account.remove(pw); location.href = location.pathname; } catch (err) { UI.toast(err.message, { bad: true }); } } }, 'Delete account')));
    }
    function passwordDialog() {
        const cur = h('input', { class: 'inp', type: 'password', placeholder: 'Current password', 'aria-label': 'Current password', autocomplete: 'current-password' }), n1 = h('input', { class: 'inp', type: 'password', placeholder: 'New password (8 or more characters)', 'aria-label': 'New password', autocomplete: 'new-password' }), n2 = h('input', { class: 'inp', type: 'password', placeholder: 'Confirm new password', 'aria-label': 'Confirm new password', autocomplete: 'new-password' });
        UI.modal('Change password', h('div', { class: 'form' }, cur, n1, n2), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Change password', onclick: async () => { if (n1.value !== n2.value) return UI.toast('The new passwords do not match.', { bad: true }); try { await FB.cloud.account.password(cur.value, n1.value); UI.toast('Password changed. Other devices were signed out.'); close(); } catch (err) { UI.toast(err.message, { bad: true }); } } })] });
    }

    // ---------- home ----------
    function taskRow(db, r) {
        const status = db.props.find((p) => p.name === 'Status'), due = db.props.find((p) => p.name === 'Due'), pri = db.props.find((p) => p.name === 'Priority');
        const done = r.cells[status.id] === 'Done'; const d = r.cells[due.id];
        return h('div', { class: 'task' + (done ? ' done' : '') }, h('button', { class: 'lcheck' + (done ? ' on' : ''), title: done ? 'Mark as to do' : 'Mark done', 'aria-label': (done ? 'Mark as to do: ' : 'Mark done: ') + FB.rowTitle(db, r), onclick: () => FB.updateRow(db.id, r.id, { Status: done ? 'To do' : 'Done' }) }, ico('check')),
            h('span', { class: 'ttitle', text: FB.rowTitle(db, r) }), r.cells[pri.id] ? h('span', { class: 'tagc c-' + (r.cells[pri.id] === 'High' ? 'red' : r.cells[pri.id] === 'Medium' ? 'orange' : 'gray'), text: r.cells[pri.id] }) : null, d ? h('span', { class: 'dchip' + (d < FB.today() && !done ? ' late' : ''), text: UI.fmtDate(d) }) : null);
    }
    function homeView() {
        const el = h('div', { class: 'screen home' }); const db = FB.ensureTasks(); const now = new Date();
        const hr = now.getHours(); const greet = hr < 5 ? 'Still up' : hr < 12 ? 'Good morning' : hr < 18 ? 'Good afternoon' : 'Good evening';
        const quick = h('input', { class: 'quick', placeholder: 'Add a task, for example: Call Sam tomorrow', 'aria-label': 'Quick add a task' });
        const addTask = () => { const t = quick.value.trim(); if (!t) return; const m = /^(.*?)\s+(today|tomorrow|next week|monday|tuesday|wednesday|thursday|friday|saturday|sunday|\+\d+[dw])$/i.exec(t); FB.addRows(db.id, [m ? { Name: m[1], Due: m[2] } : { Name: t }]); quick.value = ''; UI.toast('Task added.'); };
        quick.addEventListener('keydown', (e) => { if (e.key === 'Enter') addTask(); });
        const open = FB.query(db.id, { filters: [{ prop: 'Status', op: 'is_not', value: 'Done' }], sorts: [{ prop: 'Due', dir: 'asc' }] }); const dueId = db.props.find((p) => p.name === 'Due').id; const t0 = FB.today(), wk = FB.parseDate('+7d');
        const todayT = open.filter((r) => r.cells[dueId] && r.cells[dueId] <= t0), weekT = open.filter((r) => r.cells[dueId] > t0 && r.cells[dueId] <= wk), someday = open.filter((r) => !r.cells[dueId]);
        const recent = Object.values(FB.pages()).filter((p) => !p.trashed && p.kind !== 'tasks').sort((a, b) => b.updated - a.updated).slice(0, 6);
        const sec = (title, tasks, empty) => h('section', { class: 'card' }, h('h3', { text: title }), tasks.length ? tasks.slice(0, 8).map((r) => taskRow(db, r)) : h('p', { class: 'muted sm', text: empty }));
        el.append(h('div', { class: 'hero' }, h('h1', { text: greet }), h('p', { class: 'muted', text: now.toLocaleDateString(undefined, { weekday: 'long', month: 'long', day: 'numeric' }) + ' · ' + open.length + ' open tasks' })),
            h('div', { class: 'quickrow' }, quick, h('button', { class: 'btn pri', onclick: addTask }, ico('plus'), 'Add')),
            (() => { const favs = Object.values(FB.pages()).filter((p) => p.favorite && !p.trashed).slice(0, 8); return favs.length ? h('div', { class: 'pinned' }, h('h3', { text: 'Pinned' }), h('div', { class: 'pgrid' }, favs.map((p) => h('a', { class: 'pintile', href: '#/p/' + p.id }, h('span', { class: 'pc', style: p.cover ? FB.coverStyle(p.cover) : '' }), h('span', { class: 'pt' }, UI.pageIcon(p), h('b', { text: p.title })))))) : document.createComment(''); })(),
            h('div', { class: 'cols' }, h('div', { class: 'col' }, sec('Today and overdue', todayT, 'Nothing due. Enjoy the calm.'), sec('This week', weekT, 'Nothing coming up this week.'), someday.length ? sec('No date', someday, '') : null),
                h('div', { class: 'col' }, h('section', { class: 'card' }, h('h3', { text: 'Recent pages' }), recent.length ? recent.map((p) => h('a', { class: 'rpage', href: '#/p/' + p.id }, UI.pageIcon(p), h('span', { text: p.title }), h('small', { text: UI.ago(p.updated) }))) : h('p', { class: 'muted sm', text: 'No pages yet.' })),
                    h('section', { class: 'card' }, h('h3', { text: 'Workflows' }), FB.workflows().length ? FB.workflows().slice(0, 4).map((w) => h('a', { class: 'rpage', href: '#/workflows' }, ico('workflow'), h('span', { text: w.name }), h('small', { text: w.enabled === false ? 'off' : FB.workflowsApi.triggerText(w.trigger) }))) : h('p', { class: 'muted sm', text: 'No workflows yet. Ask the AI to build one.' })),
                    h('section', { class: 'card tpl' }, h('h3', { text: 'Start from a template' }), h('div', { class: 'tplgrid' }, FB.TEMPLATES.slice(0, 8).map((t) => h('button', { class: 'tplb', onclick: () => { const p = t.make(null); if (p.type === 'page') editing[p.id] = true; go('#/p/' + p.id); } }, ico(t.icon), t.name)))))));
        const off = FB.subscribe((k) => { if (!el.isConnected) { off(); return; } if (['db-rows', 'page-new', 'page-edit', 'page-trash', 'workflow', 'restore'].includes(k)) { clearTimeout(el._t); el._t = setTimeout(() => { if (el.isConnected && route.v === 'home') show(); }, 80); } });
        return el;
    }

    // ---------- pages ----------
    const SNIPS = [
        ['Heading 1', 'h1', '# ', 'Big section title'], ['Heading 2', 'h2', '## ', 'Section title'], ['Heading 3', 'h3', '### ', 'Small title'],
        ['Bullet list', 'list', '- ', 'A simple list'], ['Numbered list', 'list-ordered', '1. ', 'Steps in order'], ['Checklist', 'list-checks', '- [ ] \n', 'Tick things off'],
        ['Quote', 'quote', '> ', 'A quote'], ['Divider', 'minus', '\n::divider{gel|Section}\n', 'A styled line with a title'], ['Page break', 'file', '\n::pagebreak\n', 'The next part starts a new page'], ['Table', 'table', '| Column | Column | Column |\n|---|---|---|\n|  |  |  |\n', 'Rows and columns'],
        ['Callout: note', 'info', '::note Note\n\n::end\n', 'A blue box'], ['Callout: tip', 'lightbulb', '::tip Tip\n\n::end\n', 'A green box'], ['Callout: warning', 'alert-triangle', '::warning Careful\n\n::end\n', 'An orange box'],
        ['Code block', 'code', '```\n\n```\n', 'Code with a fence'], ['Columns', 'columns-3', '::columns 2\nLeft\n|||\nRight\n::end\n', 'Side by side'], ['Accordion', 'chevron-down', '::accordion\n@item Question\nAnswer\n::end\n', 'Click to open'],
        ['Agenda', 'clock', '::agenda\n- 09:00 Topic (10 min)\n::end\n', 'Timed list'], ['Table of contents', 'list', '::toc 3 Contents\n', 'Links to headings'], ['Today\'s date', 'calendar', '::date\n', 'Writes today\'s date'],
        ['Link to a page', 'link', '@@page', 'Pick a page to link'], ['Embed a database', 'table', '@@db', 'Show a database here']
    ];
    function splitBody(body) {
        const out = []; let last = 0; const re = /^[ \t]*::flowbin-db\{([^}|]+)(?:\|([^}]*))?\}[ \t]*$/gm; let m;
        while ((m = re.exec(body))) { if (m.index > last) out.push({ t: body.slice(last, m.index) }); out.push({ db: m[1].trim(), view: m[2] }); last = m.index + m[0].length; }
        if (last < body.length) out.push({ t: body.slice(last) }); return out;
    }
    function renderBody(el, p) {
        el.textContent = '';
        const parts = splitBody(p.body || '');
        if (!parts.length || !(p.body || '').trim()) { el.append(h('p', { class: 'muted placeholder', text: 'This page is empty. Click here (or press Ctrl+E) to write, or ask the AI.' })); return; }
        for (const part of parts) {
            if (part.t != null) { if (!part.t.trim()) continue; const seg = h('div', { class: 'kdseg kd-doc' }); UI.kd(seg, part.t); el.append(seg); }
            else el.append(FB.get(part.db) && FB.get(part.db).type === 'database' ? UI.dbView(part.db, { embedded: true, viewId: part.view }) : h('p', { class: 'muted', text: 'Database not found: ' + part.db }));
        }
        // ticking a checkbox saves the tick in the text
        const ticks = [...el.querySelectorAll('.kdseg .kd-tick')];
        if (ticks.length) {
            const idx = []; (p.body || '').split('\n').forEach((l, i) => { if (/^\s*[-*+]\s+\[[ xX]\]/.test(l)) idx.push(i); });
            if (idx.length === ticks.length) ticks.forEach((tk, n) => {
                tk.style.cursor = 'pointer';
                tk.addEventListener('click', () => {
                    const li = tk.closest('li'); const on = tk.getAttribute('aria-checked') !== 'true';
                    tk.setAttribute('aria-checked', String(on)); li && li.classList.toggle('done', on);
                    const ls = p.body.split('\n'); ls[idx[n]] = ls[idx[n]].replace(/\[[ xX]\]/, on ? '[x]' : '[ ]'); p.body = ls.join('\n'); p.updated = Date.now(); FB.changed('quiet');
                });
            });
        }
    }
    function pageView() {
        const pid = route.id; const real0 = FB.get(pid);
        // the page object can be replaced when someone else changes it, so handlers always reach the CURRENT one
        const p = new Proxy(real0, { get: (t, k) => (FB.get(pid) || t)[k], set: (t, k, v) => { (FB.get(pid) || t)[k] = v; return true; } });
        const el = h('div', { class: 'screen page' + (p.type === 'database' ? ' isdb' : '') + (p.type === 'chat' || p.type === 'board' ? ' isroom rm-' + p.type : '') }); const ro = FB.cloud.readOnly();
        const trail = FB.pathOf(p.id); const isEdit = !!editing[p.id] && p.type === 'page' && !ro && !p.locked;
        const title = h('input', { class: 'ptitle', value: p.title, placeholder: 'Untitled', 'aria-label': 'Page title', readonly: p.trashed || null });
        title.addEventListener('input', () => { p.title = title.value || 'Untitled'; p.updated = Date.now(); FB.changed('quiet'); });
        title.addEventListener('change', () => { drawSide(); document.title = p.title + ' · Flowbin'; });
        title.addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); if (p.type === 'page') { editing[p.id] = true; show(); setTimeout(() => { const t = main.querySelector('.editor'); t && t.focus(); }, 50); } else title.blur(); } });
        const iconBtn = h('button', { class: 'bigicon', title: 'Change the icon', 'aria-label': 'Change the icon', onclick: (e) => UI.menu(e.currentTarget, [{ label: 'Remove icon', icon: 'x', onclick: () => FB.updatePage(p.id, { icon: '' }) }].concat(UI.PAGE_ICONS.map((n) => ({ label: n, icon: n, onclick: () => FB.updatePage(p.id, { icon: n }) })))) }, UI.pageIcon(p, 'big'));
        const bar = h('div', { class: 'pbar' }, h('nav', { class: 'crumbs', 'aria-label': 'Breadcrumb' }, trail.map((t, i) => [i ? h('span', { class: 'cs', text: '/' }) : null, h('a', { href: '#/p/' + t.id, text: t.title })])), h('span', { class: 'grow' }), UI.faces(p.id), ro ? h('span', { class: 'tagc c-gray', text: 'View only' }) : null,
            p.trashed ? h('button', { class: 'btn sm pri', onclick: () => { FB.restorePage(p.id); show(); } }, 'Restore') : [
                p.type === 'page' && !ro && !p.locked ? h('button', { class: 'btn sm' + (isEdit ? ' pri' : ''), onclick: () => { if (isEdit) delete editing[p.id]; else editing[p.id] = true; show(); } }, ico(isEdit ? 'check' : 'pencil'), isEdit ? 'Done' : 'Edit') : null,
                UI.reviewButton ? UI.reviewButton(p, () => show()) : null,
                h('button', { class: 'ibtn', title: p.favorite ? 'Remove from favorites' : 'Add to favorites', 'aria-label': 'Favorite', onclick: () => { FB.updatePage(p.id, { favorite: !p.favorite }); show(); } }, ico('star', p.favorite ? 'filled' : '')),
                h('button', { class: 'ibtn', title: 'More', 'aria-label': 'More', onclick: (e) => pageMenu(e.currentTarget, p) }, ico('ellipsis'))]);
        el.append(bar); if (p.cover) el.append(h('div', { class: 'pcover', style: FB.coverStyle(p.cover) })); el.append(h('div', { class: 'phead' }, iconBtn, title)); if (p.type === 'page' || p.type === 'database') el.append(UI.tagBar(p));
        if (UI.reviewBar && p.review) el.append(UI.reviewBar(p, () => show()));
        if (UI.dailyBar && p.type === 'page') { const db = UI.dailyBar(p); if (db) el.append(db); }
        if (UI.verifyBar) { const vb = UI.verifyBar(p, () => show()); if (vb) el.append(vb); }
        if (p.locked) el.append(h('div', { class: 'lockbar' }, ico('lock'), 'This page is locked. Unlock it from the ... menu to edit.'));
        if (p.view && p.view.wide) el.classList.add('wide'); if (p.view && p.view.font) el.classList.add('font-' + p.view.font);
        if (p.type === 'database') {
            el.append(UI.dbView(p.id, {}));
            const note = h('textarea', { class: 'dbnote', rows: 2, placeholder: 'Add a description (Keydown works)...', 'aria-label': 'Description' }); note.value = p.body || ''; note.addEventListener('input', () => { p.body = note.value; p.updated = Date.now(); FB.changed('quiet'); }); el.insertBefore(note, el.querySelector('.dbblock'));
        } else if (p.type === 'chat') {
            el.append(UI.chatRoom(p));
        } else if (p.type === 'board') {
            el.append(UI.whiteboard(p));
        } else if (p.type === 'design') {
            el.append(UI.designPage(p));
        } else {
            const body = h('div', { class: 'pbody' });
            if (isEdit) body.append(editor(p)); else { renderBody(body, p); body.addEventListener('dblclick', (e) => { if (e.target.closest('a,input,button,.dbblock,select')) return; if (p.trashed) return; editing[p.id] = true; show(); }); body.addEventListener('click', (e) => { if (e.target.closest('.placeholder')) { editing[p.id] = true; show(); } }); }
            if (p.view && p.view.outline) { const wrapOl = h('div', { class: 'withol' }, body, UI.outline(p, body)); el.append(wrapOl); } else el.append(body);
            const kids = FB.children(p.id); const back = FB.backlinks(p.id);
            if (kids.length) el.append(h('section', { class: 'extra' }, h('h4', { text: 'Pages inside' }), h('div', { class: 'chips' }, kids.map((k) => h('a', { class: 'pchip', href: '#/p/' + k.id }, UI.pageIcon(k), k.title)))));
            if (back.length) el.append(h('section', { class: 'extra' }, h('h4', { text: 'Linked from' }), h('div', { class: 'chips' }, back.map((k) => h('a', { class: 'pchip', href: '#/p/' + k.id }, UI.pageIcon(k), k.title)))));
        }
        if ((p.type === 'page' || p.type === 'design') && (FB.cloud.mode === 'cloud' || FB.commentsOf(p.id).length)) el.append(UI.commentsPanel(p.id));
        el.append(h('p', { class: 'muted sm stamp', text: (p.type === 'page' ? FB.pageStats(p).words + ' words · ' + FB.pageStats(p).minutes + ' min read · ' : '') + 'Edited ' + UI.ago(p.updated) + (p.by === 'ai' ? ' · made by the AI' : p.by === 'agent' ? ' · made by an agent' : '') }));
        const off = FB.subscribe((k, info) => { if (!el.isConnected) { off(); return; } if (k === 'restore' || (k === 'page-edit' && info === p.id && !el.contains(document.activeElement)) || (k === 'page-trash' && info === p.id)) { clearTimeout(el._t); el._t = setTimeout(() => { if (el.isConnected && route.v === 'page' && route.id === p.id) { if (!FB.get(p.id)) go('#/'); else show(); } }, 60); } });
        return el;
    }
    function pageMenu(anchor, p) {
        UI.menu(anchor, [
            { label: 'Export as .kd', icon: 'download', onclick: () => UI.saveToDisk(p.title.replace(/[^\w .-]+/g, '') + (p.type === 'database' ? '.csv' : '.kd'), p.type === 'database' ? FB.toCSV(p) : '# ' + p.title + '\n\n' + p.body, p.type === 'database' ? 'text/csv' : 'text/plain') },
            { label: 'Save a copy in Files', icon: 'file', onclick: () => { const r = FB.writeFile(p.title.replace(/[^\w .-]+/g, '') + (p.type === 'database' ? '.csv' : '.kd'), p.type === 'database' ? FB.toCSV(p) : '# ' + p.title + '\n\n' + p.body); UI.toast('Saved ' + r.file.name + ' in Files.'); } },
            { label: 'Duplicate', icon: 'copy', onclick: () => { const n = FB.duplicate(p.id); if (n) go('#/p/' + n.id); } },
            { label: 'Copy link', icon: 'link', onclick: () => { try { navigator.clipboard.writeText(location.origin + location.pathname + '#/p/' + p.id); UI.toast('Link copied.'); } catch (e) { UI.toast('Could not copy.', { bad: true }); } } },
            ].concat(UI.extraPageMenu(p, show)).concat([{ sep: true }, { label: 'Move to Trash', icon: 'trash', danger: true, onclick: () => { FB.trashPage(p.id); UI.toast('Moved to the Trash.', { action: ['Undo', () => FB.restorePage(p.id)] }); go('#/'); } }
        ]), { right: true });
    }

    // ---------- the page editor (Keydown source with a toolbar and a slash menu) ----------
    function editor(p) {
        const ta = h('textarea', { class: 'editor', 'aria-label': 'Page text (Keydown)', spellcheck: 'true', placeholder: 'Start writing... type / for blocks, [[ to link a page.' }); const hlw = FB.kdUI.highlight(ta); ta.value = p.body || '';
        const kt = FB.kdUI.toolbar(ta, {
            blockItems: () => SNIPS.filter((s) => !/^(Heading|Bullet|Numbered|Quote|Checklist)/.test(s[0])).map((s) => ({ label: s[0], icon: s[1], sub: s[3], onclick: () => applySnip(s) })),
            extra: (ins) => [h('i', { class: 'vsep' }), h('button', { class: 'btn sm', title: 'Link to a page  [[Page]]', onmousedown: (e) => e.preventDefault(), onclick: () => applySnip(SNIPS.find((s) => s[2] === '@@page')) }, ico('link'), 'Page'), h('button', { class: 'btn sm', title: 'Embed a database view', onmousedown: (e) => e.preventDefault(), onclick: () => applySnip(SNIPS.find((s) => s[2] === '@@db')) }, ico('table'), 'Database')]
        });
        const tools = kt.tools, wrap = kt.wrap, insert = kt.insert, linePrefix = kt.linePrefix;
        let slash = null;
        const closeSlash = () => { if (slash) { slash.el.remove(); slash = null; } };
        function applySnip(s, fromSlash) {
            if (fromSlash) { const e = ta.selectionStart; ta.setRangeText('', fromSlash, e, 'end'); }
            if (s[2] === '@@page') { const pages = Object.values(FB.pages()).filter((x) => !x.trashed && x.id !== p.id); UI.menu(tools, pages.slice(0, 40).map((x) => ({ label: x.title, icon: x.type === 'database' ? 'table' : 'file', onclick: () => insert('[[' + x.title + ']]') }))); }
            else if (s[2] === '@@db') UI.embedDialog((txt) => insert(txt));
            else insert(s[2]);
        }
        const slashUpdate = () => {
            const pos = ta.selectionStart; const ls = ta.value.lastIndexOf('\n', pos - 1) + 1; const line = ta.value.slice(ls, pos); const m = /(^|\s)\/([\w ]*)$/.exec(line);
            if (!m) { closeSlash(); return; }
            const q = m[2].toLowerCase(); const start = pos - m[2].length - 1; const items = SNIPS.filter((s) => s[0].toLowerCase().includes(q)).slice(0, 8);
            if (!items.length) { closeSlash(); return; }
            if (!slash) { slash = { el: h('div', { class: 'menu slash', role: 'listbox' }), i: 0 }; document.body.append(slash.el); }
            slash.items = items; slash.start = start; slash.i = Math.min(slash.i, items.length - 1);
            slash.el.textContent = ''; items.forEach((s, i) => slash.el.append(h('button', { class: 'mitem' + (i === slash.i ? ' on' : ''), role: 'option', onmousedown: (e) => { e.preventDefault(); closeSlashApply(i); } }, ico(s[1]), h('span', { text: s[0] }), h('small', { text: s[3] }))));
            const rect = caretRect(ta); UI.place(slash.el, { x: rect.x, y: rect.y }, {});
        };
        const closeSlashApply = (i) => { const s = slash.items[i], st = slash.start; closeSlash(); applySnip(s, st); };
        ta.addEventListener('input', () => { p.body = ta.value; p.updated = Date.now(); FB.changed('quiet'); slashUpdate(); });
        ta.addEventListener('keydown', (e) => {
            if (slash) { if (e.key === 'ArrowDown') { e.preventDefault(); slash.i = (slash.i + 1) % slash.items.length; slashUpdate(); return; } if (e.key === 'ArrowUp') { e.preventDefault(); slash.i = (slash.i + slash.items.length - 1) % slash.items.length; slashUpdate(); return; } if (e.key === 'Enter' || e.key === 'Tab') { e.preventDefault(); closeSlashApply(slash.i); return; } if (e.key === 'Escape') { e.preventDefault(); closeSlash(); return; } }
            if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'b') { e.preventDefault(); wrap('**', '**'); }
            if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'i') { e.preventDefault(); wrap('*', '*'); }
            if (e.key === 'Enter' && !e.shiftKey) {   // keep list markers going
                const pos = ta.selectionStart; const ls = ta.value.lastIndexOf('\n', pos - 1) + 1; const line = ta.value.slice(ls, pos); const m = /^(\s*)([-*]\s\[[ x]\]\s|[-*]\s|\d+\.\s)(.*)$/.exec(line);
                if (m) { e.preventDefault(); if (!m[3].trim()) { ta.setRangeText('', ls, pos, 'end'); } else { let mark = m[2]; const n = /^(\d+)\./.exec(mark); if (n) mark = (parseInt(n[1], 10) + 1) + '. '; mark = mark.replace('[x]', '[ ]'); ta.setRangeText('\n' + m[1] + mark, pos, ta.selectionEnd, 'end'); } ta.dispatchEvent(new Event('input')); }
            }
            if (e.key === 'Tab') { e.preventDefault(); insert('    '); }
        });
        ta.addEventListener('blur', () => { setTimeout(closeSlash, 150); FB.cloud.setEditing(false); });
        ta.addEventListener('focus', () => FB.cloud.setEditing(true));
        // someone else (or an agent) changed this page while it is open here: their change is merged into the text and the caret stays put
        const offRemote = FB.subscribe((k, info) => { if (!ta.isConnected) { offRemote(); return; } if (k !== 'remote-page' || info !== p.id) return; const nv = p.body || ''; if (nv === ta.value) return; const s0 = ta.selectionStart, e0 = ta.selectionEnd, old = ta.value; let pre = 0; while (pre < old.length && pre < nv.length && old[pre] === nv[pre]) pre++; let suf = 0; while (suf < old.length - pre && suf < nv.length - pre && old[old.length - 1 - suf] === nv[nv.length - 1 - suf]) suf++; const shift = (pos) => (pos <= pre ? pos : pos >= old.length - suf ? pos + (nv.length - old.length) : pre); ta.value = nv; ta.setSelectionRange(shift(s0), shift(e0)); ta.style.height = 'auto'; ta.style.height = Math.max(320, ta.scrollHeight + 4) + 'px'; });
        const autosize = () => { ta.style.height = 'auto'; ta.style.height = Math.max(320, ta.scrollHeight + 4) + 'px'; };
        ta.addEventListener('input', autosize); setTimeout(() => { autosize(); if (!p.body) ta.focus(); }, 30);
        return h('div', { class: 'editwrap' }, tools, hlw);
    }
    // where the caret is on screen (a hidden mirror copy of the textarea)
    function caretRect(ta) {
        const r = ta.getBoundingClientRect(); const cs = getComputedStyle(ta); const d = h('div'); const props = ['fontFamily', 'fontSize', 'fontWeight', 'lineHeight', 'letterSpacing', 'padding', 'borderWidth', 'whiteSpace', 'wordBreak', 'boxSizing', 'width'];
        d.style.cssText = 'position:absolute;visibility:hidden;white-space:pre-wrap;word-wrap:break-word;top:0;left:-9999px;'; props.forEach((k) => { d.style[k] = cs[k]; }); d.style.whiteSpace = 'pre-wrap';
        d.textContent = ta.value.slice(0, ta.selectionStart); const sp = h('span', { text: '.' }); d.append(sp); document.body.append(d);
        const x = r.left + sp.offsetLeft - ta.scrollLeft, y = r.top + sp.offsetTop - ta.scrollTop + (parseFloat(cs.lineHeight) || 22); d.remove(); return { x, y };
    }

    // ---------- files ----------
    function fileEditor(f) {
        const ta = h('textarea', { class: 'filein', spellcheck: 'false', 'aria-label': 'File contents' }); const isKd = ['kd', 'kn'].includes(FB.extOf(f.name)); const hlw = isKd ? FB.kdUI.highlight(ta, 'kdfile') : null; ta.value = f.content; const kt = isKd ? FB.kdUI.toolbar(ta, { blockItems: () => SNIPS.filter((s) => !/^(Heading|Bullet|Numbered|Quote|Checklist)/.test(s[0]) && !s[2].startsWith('@@')).map((s) => ({ label: s[0], icon: s[1], sub: s[3], onclick: () => { ta.focus(); ta.setRangeText(s[2], ta.selectionStart, ta.selectionEnd, 'end'); ta.dispatchEvent(new Event('input')); } })) }) : null;
        const prev = h('div', { class: 'kdseg kd-doc fileprev', style: 'display:none' }); let showP = false;
        const isDoc = ['kd', 'md', 'txt'].includes(FB.extOf(f.name));
        UI.modal(f.name, h('div', { class: 'fileed' }, kt ? kt.tools : null, hlw || ta, prev), { wide: true, footer: (close) => [
            h('button', { class: 'btn danger', onclick: async () => { if (await UI.confirm('Delete ' + f.name + '?', 'This file will be removed from Files.', 'Delete', true)) { FB.deleteFile(f.id); close(); } } }, ico('trash')),
            h('span', { class: 'grow' }),
            isDoc ? h('button', { class: 'btn', onclick: (e) => { showP = !showP; (hlw || ta).style.display = showP ? 'none' : ''; if (kt) kt.tools.style.display = showP ? 'none' : ''; prev.style.display = showP ? '' : 'none'; if (showP) UI.kd(prev, ta.value); e.currentTarget.lastChild.textContent = showP ? 'Edit' : 'Preview'; } }, ico('eye'), h('span', { text: 'Preview' })) : null,
            h('button', { class: 'btn', onclick: () => { const p = FB.extOf(f.name) === 'csv' ? FB.fromCSV(f.name.replace(/\.[^.]+$/, ''), ta.value, null) : FB.createPage({ title: f.name.replace(/^.*\//, '').replace(/\.[^.]+$/, ''), body: ta.value }); close(); go('#/p/' + p.id); } }, ico('file-plus'), 'Open as page'),
            h('button', { class: 'btn', onclick: () => UI.saveToDisk(f.name, ta.value, f.mime) }, ico('download'), 'Save to computer'),
            h('button', { class: 'btn pri', onclick: () => { FB.writeFile(f.name, ta.value); UI.toast('Saved.'); close(); } }, 'Save')] });
    }
    function filesView() {
        const el = h('div', { class: 'screen files' });
        const draw = () => {
            el.textContent = ''; const files = FB.listFiles();
            const up = h('input', { type: 'file', multiple: true, style: 'display:none', onchange: async (e) => { for (const f of e.target.files) { try { const t = await f.text(); if (/\.(fbin|flowbin)$/i.test(f.name)) { FB.importWorkspace(t, true); UI.toast('Imported the workspace.'); } else FB.writeFile(f.name, t); } catch (err) { UI.toast('Could not read ' + f.name, { bad: true }); } } } });
            el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: 'Files' }), h('p', { class: 'muted', text: 'Everything you or the AI write to a file lives here: .kd, .md, .csv, .json, .html and more. Download anything to your computer.' })), h('div', { class: 'row gap' }, up, h('button', { class: 'btn', onclick: () => up.click() }, ico('upload'), 'Upload'), h('button', { class: 'btn pri', onclick: async () => { const n = await UI.ask('New file', 'File name, like notes.kd', 'untitled.kd', 'Create'); if (n && n.trim()) { const r = FB.writeFile(n.trim(), ''); fileEditor(r.file); } } }, ico('plus'), 'New file'))));
            if (!files.length) el.append(h('div', { class: 'empty' }, h('img', { class: 'bunmark', src: 'brand/assets/bun-orange.svg', width: 84, height: 69, alt: 'Bun' }), h('p', { text: 'No files yet.' }), h('p', { class: 'muted', text: 'Ask the AI: "Write a project brief as a .kd file".' })));
            else el.append(h('div', { class: 'ftable' }, files.map((f) => h('div', { class: 'frow' }, h('button', { class: 'fname', onclick: () => fileEditor(f) }, ico(f.name.endsWith('.csv') ? 'table' : 'file'), h('span', { text: f.name })), h('span', { class: 'muted sm', text: f.by === 'ai' ? 'by the AI' : '' }), h('span', { class: 'muted sm', text: (f.content.length > 1024 ? (f.content.length / 1024).toFixed(1) + ' KB' : f.content.length + ' B') }), h('span', { class: 'muted sm', text: UI.ago(f.updated) }), h('button', { class: 'ibtn', title: 'Save to computer', 'aria-label': 'Save ' + f.name + ' to computer', onclick: () => UI.saveToDisk(f.name, f.content, f.mime) }, ico('download')), h('button', { class: 'ibtn', title: 'Delete', 'aria-label': 'Delete ' + f.name, onclick: async () => { if (await UI.confirm('Delete ' + f.name + '?', 'This file will be removed.', 'Delete', true)) FB.deleteFile(f.id); } }, ico('trash'))))));
        };
        draw(); const off = FB.subscribe((k) => { if (!el.isConnected) { if (el._s) off(); return; } el._s = true; if (k === 'file' || k === 'restore') draw(); });
        return el;
    }
    function trashView() {
        const el = h('div', { class: 'screen' }); const t = Object.values(FB.pages()).filter((p) => p.trashed && !(p.parent && FB.get(p.parent) && FB.get(p.parent).trashed));
        el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: 'Trash' }), h('p', { class: 'muted', text: 'Deleted pages wait here until you empty the Trash.' })), t.length ? h('button', { class: 'btn danger', onclick: async () => { if (await UI.confirm('Empty the Trash?', 'These pages will be gone for good.', 'Empty Trash', true)) { FB.emptyTrash(); show(); } } }, ico('trash'), 'Empty Trash') : null));
        if (!t.length) el.append(h('div', { class: 'empty' }, h('img', { class: 'bunmark', src: 'brand/assets/bun-orange.svg', width: 84, height: 69, alt: 'Bun' }), h('p', { text: 'The Trash is empty.' })));
        else el.append(h('div', { class: 'ftable' }, t.map((p) => h('div', { class: 'frow' }, h('a', { class: 'fname', href: '#/p/' + p.id }, UI.pageIcon(p), h('span', { text: p.title })), h('span', { class: 'muted sm', text: UI.ago(p.trashedAt || p.updated) }), h('button', { class: 'btn sm', onclick: () => { FB.restorePage(p.id); show(); } }, 'Restore'), h('button', { class: 'btn sm danger', onclick: async () => { if (await UI.confirm('Delete "' + p.title + '" forever?', 'This cannot be undone.', 'Delete', true)) { FB.deleteForever(p.id); show(); } } }, ico('trash'))))));
        return el;
    }

    // ---------- settings ----------
    const mq = root.matchMedia ? root.matchMedia('(prefers-color-scheme: light)') : null;
    function applyTheme() {
        const pref = localStorage.getItem('flowbin_theme') || 'dark';
        const t = pref === 'system' ? (mq && mq.matches ? 'light' : 'dark') : pref;
        document.documentElement.dataset.theme = t;
        if (UI.kdTheme) UI.kdTheme(t === 'dark');
        const m = document.querySelector('meta[name="theme-color"]'); if (m) m.setAttribute('content', t === 'light' ? '#ffffff' : '#050505');
    }
    if (mq && mq.addEventListener) mq.addEventListener('change', () => { if (localStorage.getItem('flowbin_theme') === 'system') applyTheme(); });
    function settingsView() {
        const el = h('div', { class: 'screen settings' });
        const sec = (title, desc, ...kids) => h('section', { class: 'card setc' }, h('h3', { text: title }), desc ? h('p', { class: 'muted sm', text: desc }) : null, ...kids);
        const row = (label, ctl, note) => h('label', { class: 'srow' }, h('span', {}, h('b', { text: label }), note ? h('small', { class: 'muted', text: note }) : null), ctl);
        const theme = localStorage.getItem('flowbin_theme') || 'dark';
        const usage = (() => { try { return (localStorage.getItem('flowbin_workspace_v1') || '').length; } catch (e) { return 0; } })();
        el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: 'Settings' }))),
            accountSection(sec, row),
            sec('Reminders', 'Flowbin reminds you about tasks that are due while it is open (after 9:00 each day).', row('Desktop notifications', h('button', { class: 'btn sm', onclick: () => FB.reminders.ask() }, 'Turn on notifications'), (root.Notification ? 'Currently: ' + Notification.permission : 'Not supported here'))),
            sec('Appearance', '', row('Theme', h('select', { class: 'sel', onchange: (e) => { localStorage.setItem('flowbin_theme', e.target.value); applyTheme(); } }, [['dark', 'Dark'], ['light', 'Light'], ['system', 'Match my device']].map(([k, n]) => h('option', { value: k, selected: theme === k, text: n }))))),
            sec('Plugins', 'Plugins add commands and features to Flowbin. They are code that runs in this page, so only install ones you trust.', h('div', { class: 'row gap wrap' }, h('button', { class: 'btn', onclick: () => root.RadiiPlugins && RadiiPlugins.openManager('flowbin') }, ico('settings'), 'Manage plugins'))),
            sec('Your data', 'Everything is saved in this browser (' + (usage / 1024).toFixed(0) + ' KB used). Export a backup now and then.',
                h('div', { class: 'row gap wrap' }, h('button', { class: 'btn', onclick: () => UI.saveToDisk('workspace-' + FB.today() + '.fbin', FB.exportWorkspace(), 'application/json') }, ico('download'), 'Save workspace (.fbin)'),
                    h('button', { class: 'btn', onclick: () => UI.exportZip() }, ico('download'), 'Export as ZIP (pages, CSV, files)'), h('button', { class: 'btn', onclick: () => UI.importDialog(null) }, ico('upload'), 'Import files'),
                    h('button', { class: 'btn', onclick: () => { const i = h('input', { type: 'file', accept: '.fbin,.flowbin,.json', onchange: async (e) => { try { const t = await e.target.files[0].text(); const merge = await UI.confirm('Import workspace', 'Add it to what you have (OK), or cancel to keep things as they are.', 'Add to my workspace'); if (merge) { FB.importWorkspace(t, true); UI.toast('Imported.'); show(); } } catch (err) { UI.toast(err.message, { bad: true }); } } }); i.click(); } }, ico('upload'), 'Import'),
                    h('button', { class: 'btn danger', onclick: async () => { if (await UI.confirm('Erase everything?', 'All pages, databases, files, workflows and chats in this browser will be deleted. Export a backup first.', 'Erase everything', true)) { FB.reset(); go('#/'); } } }, ico('trash'), 'Erase everything'))),
            sec('Keyboard', '', h('dl', { class: 'keys' }, [['Ctrl K', 'Search and commands'], ['Ctrl J', 'Open or close the AI'], ['Ctrl E', 'Edit or finish editing a page'], ['Ctrl Alt N', 'New page'], ['Ctrl Shift T', 'Quick add a task'], ['/', 'Block menu while writing']].map(([k, d]) => [h('dt', {}, h('kbd', { text: k })), h('dd', { text: d })]))),
            sec('About', '', h('p', { class: 'muted sm' }, 'Flowbin is part of Radii Office and is free software (Unlicense and CC0). Froggy, the Flowbin mascot, is licensed under CC0 (see the brand kit at /flowbin/brand/). Icons are from Vadivam (MIT). Pages are Keydown documents, files are plain text, and databases export as CSV.')));
        return el;
    }

    // ---------- search / command palette ----------
    UI.palette = function (initial) {
        const inp = h('input', { class: 'palin', placeholder: 'Search pages, rows and files, or type a command...', 'aria-label': 'Search', value: initial || '' }); const res = h('div', { class: 'palres', role: 'listbox' }); let items = [], sel = 0;
        const cmds = [['file-plus', 'New page', () => { const p = FB.createPage({}); editing[p.id] = true; go('#/p/' + p.id); }], ['table', 'New database', () => { const d = FB.createDatabase({ title: 'Untitled database', properties: [{ name: 'Status', type: 'status' }, { name: 'Date', type: 'date' }] }); go('#/p/' + d.id); }], ['list-checks', 'Quick add a task', () => quickTask()], ['workflow', 'Workflows', () => go('#/workflows')], ['folder', 'Files', () => go('#/files')], ['settings', 'Settings', () => go('#/settings')], ['home', 'Overview', () => go('#/')], ['trash', 'Trash', () => go('#/trash')], ['git-branch', 'Graph of pages', () => go('#/graph')], ['layout-grid', 'Browse templates', () => UI.templateGallery(null)], ['upload', 'Import files', () => UI.importDialog(null)], ['download', 'Export everything as ZIP', () => UI.exportZip()], ['clock', 'Focus timer', () => UI.focusTimer()], ['expand', 'Focus mode (just the page)', () => UI.focusMode()], ['play', 'Present this page as slides', () => { const r = FB.pageRoute(); if (r && FB.get(r).type === 'page') UI.present(FB.get(r)); else UI.toast('Open a page first.', { bad: true }); }], ['sun', 'Switch theme (dark and light)', () => { localStorage.setItem('flowbin_theme', document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark'); applyTheme(); }], ['info', 'Keyboard shortcuts', () => UI.shortcuts()]];
        if (root.RadiiPlugins) RadiiPlugins.commands('flowbin').forEach((c) => cmds.push(['settings', c.label, () => RadiiPlugins.runCommand('flowbin', c.id)]));
        const m = UI.modal('Search', h('div', {}, inp, res), { nofocus: false });
        m.box.classList.add('palette');
        const draw = () => {
            const q = inp.value.trim(); items = [];
            if (q && /^#\S+$/.test(q)) { const tg = q.slice(1).toLowerCase(); Object.values(FB.pages()).filter((x) => !x.trashed && (x.tags || []).some((t2) => t2.startsWith(tg))).slice(0, 12).forEach((x) => items.push({ icon: x.type === 'database' ? 'table' : 'file', text: x.title, sub: '#' + (x.tags || []).join(' #'), run: () => go('#/p/' + x.id) })); }
            else if (q) { let qq = q, only = ''; const tm = /\btype:(page|database|file|row)\b/i.exec(qq); if (tm) { only = tm[1].toLowerCase(); qq = qq.replace(tm[0], '').trim(); } FB.search(qq || ' ', 30).filter((r) => !only || r.kind === only).slice(0, 12).forEach((r) => items.push({ icon: r.kind === 'row' ? 'table' : r.kind === 'file' ? 'file' : r.kind === 'database' ? 'table' : 'file', text: r.title, sub: r.kind === 'row' ? 'row in ' + r.in : r.snippet || r.kind, run: () => { r.kind === 'file' ? go('#/files') : r.kind === 'row' ? go('#/p/' + r.db) : go('#/p/' + r.id); } })); }
            else Object.values(FB.pages()).filter((p) => !p.trashed).sort((a, b) => b.updated - a.updated).slice(0, 6).forEach((p) => items.push({ icon: p.type === 'database' ? 'table' : 'file', text: p.title, sub: 'recent', run: () => go('#/p/' + p.id) }));
            cmds.filter((c) => !q || c[1].toLowerCase().includes(q.toLowerCase())).forEach((c) => items.push({ icon: c[0], text: c[1], sub: 'command', run: c[2] }));
            sel = Math.min(sel, items.length - 1); res.textContent = '';
            items.forEach((it, i) => res.append(h('button', { class: 'palr' + (i === sel ? ' on' : ''), role: 'option', onclick: () => { m.close(); it.run(); } }, ico(it.icon), h('span', { text: it.text }), h('small', { text: it.sub }))));
        };
        inp.addEventListener('input', () => { sel = 0; draw(); });
        inp.addEventListener('keydown', (e) => { if (e.key === 'ArrowDown') { e.preventDefault(); sel = (sel + 1) % items.length; draw(); } else if (e.key === 'ArrowUp') { e.preventDefault(); sel = (sel + items.length - 1) % items.length; draw(); } else if (e.key === 'Enter') { e.preventDefault(); const it = items[sel]; if (it) { m.close(); it.run(); } } });
        draw();
    };
    function quickTask() {
        const inp = h('input', { class: 'inp', placeholder: 'Call Sam tomorrow', 'aria-label': 'Task' });
        const m = UI.modal('Quick add a task', h('div', { class: 'form' }, inp, h('p', { class: 'muted sm', text: 'End with today, tomorrow, friday or +3d to set a due date.' })), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Add task', onclick: () => add(close) })] });
        const add = (close) => { const t = inp.value.trim(); if (!t) return; const mm = /^(.*?)\s+(today|tomorrow|next week|monday|tuesday|wednesday|thursday|friday|saturday|sunday|\+\d+[dw])$/i.exec(t); FB.addRows(FB.ensureTasks().id, [mm ? { Name: mm[1], Due: mm[2] } : { Name: t }]); close(); UI.toast('Task added.'); };
        inp.addEventListener('keydown', (e) => { if (e.key === 'Enter') add(m.close); });
    }

    // ---------- keys, boot ----------
    document.addEventListener('keydown', (e) => {
        const mod = e.ctrlKey || e.metaKey; const k = e.key.toLowerCase();
        if (mod && k === 'k') { e.preventDefault(); UI.palette(); }
        else if (mod && e.altKey && k === 'n') { e.preventDefault(); const p = FB.createPage({}); editing[p.id] = true; go('#/p/' + p.id); }
        else if (mod && e.shiftKey && k === 't') { e.preventDefault(); quickTask(); }
        else if (mod && k === 'e' && route.v === 'page' && FB.get(route.id) && FB.get(route.id).type === 'page') { e.preventDefault(); if (editing[route.id]) delete editing[route.id]; else editing[route.id] = true; show(); }
    });
    window.addEventListener('hashchange', show);
    document.addEventListener('click', (e) => { const a = e.target.closest && e.target.closest('a[href^="#/"]'); if (a) { e.preventDefault(); go(a.getAttribute('href')); } });

    async function boot() {
        applyTheme(); await FB.cloud.start(); FB.load();
        const app = h('div', { id: 'app' }); side = h('nav', { id: 'side', 'aria-label': 'Sidebar' }); main = h('main', { id: 'main' });
        const top = h('div', { class: 'mobbar' }, h('button', { class: 'ibtn', 'aria-label': 'Menu', onclick: () => document.body.classList.toggle('sideopen') }, ico('menu')), h('b', { text: 'Flowbin' }), h('span', { class: 'grow' }), h('button', { class: 'ibtn', 'aria-label': 'Search', onclick: () => UI.palette() }, ico('search')));
        app.append(top, side, main, h('button', { class: 'showside ibtn', title: 'Show the sidebar', 'aria-label': 'Show the sidebar', onclick: () => document.body.classList.remove('sidehid') }, ico('panel-left')), h('div', { class: 'scrim', onclick: () => document.body.classList.remove('sideopen') }));
        document.body.append(app);
        FB.subscribe((k) => { if (['page-new', 'page-edit', 'page-move', 'page-trash', 'page-restore', 'page-delete', 'restore', 'msg', 'chat-read'].includes(k)) { clearTimeout(boot._t); boot._t = setTimeout(drawSide, 40); } if (k === 'restore') show(); if (k === 'activity' || k === 'members') { clearTimeout(boot._t2); boot._t2 = setTimeout(drawSide, 60); } if (k === 'quota') UI.toast('This browser is out of room for Flowbin. Export a backup and delete some files.', { bad: true, ms: 8000 }); });
        FB.workflowsApi.start(); FB.cloud.ready(); FB.reminders.start();
        // designs sent from Pally arrive as new pages
        try { const q = JSON.parse(localStorage.getItem('pally_to_flowbin') || '[]'); if (q.length) { localStorage.removeItem('pally_to_flowbin'); let last; q.forEach((d) => { last = FB.createPage({ title: d.title, icon: '🎨', body: d.body }); }); if (last) location.hash = '#/p/' + last.id; } } catch (e) { }
        // a design sent from Pally on its own address arrives as a message
        if (window.opener && /[?&]from=pally/.test(location.search)) {
            window.addEventListener('message', (ev) => { if (ev.origin !== 'https://pally.radii-office.com' || !ev.data || ev.data.t !== 'pally-design' || !ev.data.item) return; const d = ev.data.item; const pg = FB.createPage({ title: String(d.title || 'Pally design').slice(0, 120), icon: '🎨', body: String(d.body || '').slice(0, 5000000) }); location.hash = '#/p/' + pg.id; });
            try { window.opener.postMessage({ t: 'flowbin-ready' }, 'https://pally.radii-office.com'); } catch (e) { }
        }
        show();
        if ('serviceWorker' in navigator && location.protocol.startsWith('http')) { /* offline.js handles caching for the suite */ }
    }
    FB.pageRoute = () => (route.v === 'page' ? route.id : null);
    root.Flowbin.boot = boot; FB.show = show; FB.setEditing = (id, v) => { if (v) editing[id] = true; else delete editing[id]; };
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot); else boot();
})(typeof window !== 'undefined' ? window : globalThis);
