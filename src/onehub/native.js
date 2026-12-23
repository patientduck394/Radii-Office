/* Onehub's own apps: Files (every document of every Radii app), App Store, Settings, and the mini apps Notes, Calculator, Clock and Sketch. */
(function () {
  'use strict';
  const OH = window.OH, h = OH.h, st = OH.state, N = OH.native = {};
  const mut = (t) => h('p', { class: 'mut', text: t });
  const sw = (on, fn) => h('button', { class: 'toggle' + (on ? ' on' : ''), role: 'switch', 'aria-checked': String(!!on), onclick: (e) => { const b = e.currentTarget, v = !b.classList.contains('on'); b.classList.toggle('on', v); b.setAttribute('aria-checked', String(v)); fn(v); } }, h('i'));
  const row = (label, hint, ctl) => h('div', { class: 'srow' }, h('div', {}, h('b', { text: label }), hint ? h('small', { text: hint }) : null), ctl);
  const head = (title, ...right) => h('div', { class: 'nhead' }, h('h2', { text: title }), h('div', { class: 'sp' }), ...right);

  // ---------- Files ----------
  N.files = (body) => {
    let q = '', only = '';
    const wrap = h('div', { class: 'files' }), list = h('div', { class: 'fgrid' }), chips = h('div', { class: 'chips' });
    const search = h('input', { type: 'search', placeholder: 'Search every document', 'aria-label': 'Search documents', oninput: (e) => { q = e.target.value.toLowerCase(); draw(); } });
    const draw = () => {
      const all = OH.docs(), apps = [...new Set(all.map((d) => d.app))];
      chips.textContent = ''; chips.appendChild(h('button', { class: only ? '' : 'on', onclick: () => { only = ''; draw(); } }, 'All (' + all.length + ')'));
      apps.forEach((a) => { const ap = OH.findApp(a); chips.appendChild(h('button', { class: only === a ? 'on' : '', onclick: () => { only = a; draw(); } }, (ap ? ap.name : a) + ' (' + all.filter((d) => d.app === a).length + ')')); });
      list.textContent = '';
      const docs = all.filter((d) => (!only || d.app === only) && (!q || d.name.toLowerCase().includes(q) || d.app.includes(q)));
      docs.forEach((d) => { const ap = OH.findApp(d.app); list.appendChild(h('div', { class: 'fcard', onclick: () => ap ? OH.open(d.app, { file: d.id }) : null }, ap ? OH.iconEl(ap, 'md') : h('span', { class: 'sq md letter', text: d.app.slice(0, 1).toUpperCase() }), h('div', { class: 'tx' }, h('b', { text: d.name }), h('small', { text: (ap ? ap.name : d.app) + (d.modified ? ' · ' + OH.ago(d.modified) : '') + (d.size ? ' · ' + OH.kb(d.size) : '') })), h('button', { class: 'ghost', title: 'Rename', onclick: async (e) => { e.stopPropagation(); const nm = prompt('New name for this document', d.name); if (!nm || nm === d.name) return; try { const reg = JSON.parse(OH.mirror[d.regKey]); reg.docs[d.id].name = nm.slice(0, 80); reg.docs[d.id].auto = false; await OH.sync.push(d.regKey, JSON.stringify(reg)); draw(); } catch (err) { alert('Could not rename: ' + err.message); } } }, 'Rename'))); });
      if (!docs.length) list.appendChild(h('div', { class: 'empty' }, h('b', { text: all.length ? 'Nothing matches that' : 'No documents yet' }), mut(all.length ? 'Try another word.' : OH.sync.status === 'error' ? 'Onehub could not reach your Radii apps: ' + OH.sync.error : 'Make something in a Radii app and it shows up here at once. Onehub imports every save by itself.')));
      const total = Object.keys(OH.mirror).length; foot.textContent = total + ' saves from your Radii apps are kept in Onehub' + (OH.state.lastSync ? ' · last updated ' + OH.ago(OH.state.lastSync) : '');
    };
    const foot = h('p', { class: 'mut foot' });
    wrap.append(head('Files', search), chips, list, foot); body.appendChild(wrap);
    const off = OH.on('saves', () => { if (wrap.isConnected) draw(); else off(); }); draw();
    N.files.refresh = draw;
  };

  // ---------- App Store ----------
  N.store = (body) => {
    let tab = 'discover', q = '';
    const wrap = h('div', { class: 'store' }), content = h('div', { class: 'scont' });
    const tabs = [['discover', 'Discover'], ['radii', 'Radii apps'], ['mini', 'Mini apps'], ['web', 'Web apps']];
    const bar = h('div', { class: 'chips' }); const search = h('input', { type: 'search', placeholder: 'Search apps', oninput: (e) => { q = e.target.value.toLowerCase(); draw(); } });
    const card = (a) => {
      const on = OH.isInstalled(a.id), core = a.core;
      return h('div', { class: 'acard' }, OH.iconEl(a, 'md'), h('div', { class: 'tx' }, h('b', { text: a.name }), h('small', { text: a.desc || '' })), core ? h('span', { class: 'mut sm', text: 'Built in' }) : on ? h('div', { class: 'ab' }, h('button', { class: 'pill', onclick: () => OH.open(a.id) }, 'Open'), h('button', { class: 'ghost', onclick: () => { OH.uninstall(a.id); draw(); } }, 'Remove')) : h('button', { class: 'pill pri', onclick: () => { OH.install(a.id); draw(); OH.notify({ app: 'system', title: a.name + ' installed', body: 'Find it on your home screen', key: 'inst:' + a.id + ':' + Date.now() }); } }, 'Get'));
    };
    const group = (title, apps) => apps.length ? h('section', {}, h('h3', { text: title }), h('div', { class: 'agrid' }, apps.map(card))) : null;
    const draw = () => {
      bar.textContent = ''; tabs.forEach(([k, l]) => bar.appendChild(h('button', { class: tab === k ? 'on' : '', onclick: () => { tab = k; draw(); } }, l)));
      content.textContent = '';
      const match = (a) => !q || (a.name + ' ' + (a.desc || '') + ' ' + (a.group || '')).toLowerCase().includes(q);
      const radii = window.OH_CATALOG.filter(match), mini = window.OH_NATIVE.filter(match);
      if (q) { content.append(group('Results', radii.concat(mini, (st.web || []).filter(match))) || mut('No app matches that.')); return; }
      if (tab === 'discover') {
        const feat = OH.findApp('phosphor');
        content.append(h('div', { class: 'feature' }, OH.iconEl(feat, 'lg'), h('div', {}, h('small', { text: 'FEATURED' }), h('h3', { text: 'Phosphor' }), h('p', { text: 'Chat with your teams. Onehub brings in your account, your themes and your unread messages.' })), h('button', { class: 'pill pri', onclick: () => { OH.install('phosphor'); OH.open('phosphor'); } }, OH.isInstalled('phosphor') ? 'Open' : 'Get')));
        [...new Set(window.OH_CATALOG.map((a) => a.group))].forEach((g) => content.appendChild(group(g, window.OH_CATALOG.filter((a) => a.group === g))));
        content.appendChild(group('Mini apps', window.OH_NATIVE.filter((a) => a.group === 'Mini apps')));
      } else if (tab === 'radii') content.appendChild(group('Radii Office', window.OH_CATALOG));
      else if (tab === 'mini') content.appendChild(group('Mini apps made for Onehub', window.OH_NATIVE.filter((a) => a.group === 'Mini apps')));
      else {
        const nm = h('input', { type: 'text', placeholder: 'Name, like Calendar' }), url = h('input', { type: 'url', placeholder: 'https://example.com' });
        content.append(h('div', { class: 'addweb' }, h('h3', { text: 'Add a web app' }), mut('Any website can sit on your home screen. Some sites do not allow being shown inside Onehub: those open in a new tab.'), h('div', { class: 'frow' }, nm, url, h('button', { class: 'pill pri', onclick: () => { let u = url.value.trim(); if (!/^https:\/\//i.test(u)) { alert('Use a web address that starts with https://'); return; } if (!nm.value.trim()) nm.value = new URL(u).hostname.replace(/^www\./, ''); const a = { id: 'web-' + OH.uid(), name: nm.value.trim().slice(0, 24), url: u, kind: 'web', mode: /radii-office\.com/.test(u) ? 'frame' : 'tab', group: 'Web apps', desc: new URL(u).hostname, hue: [['#7dd3fc', '#0369a1'], ['#fdba74', '#ea580c'], ['#86efac', '#15803d'], ['#c4b5fd', '#6d28d9']][Math.floor(Math.random() * 4)] }; st.web.push(a); OH.save(); OH.emit('state'); draw(); } }, 'Add'))), group('Your web apps', st.web || []));
      }
    };
    wrap.append(head('App Store', search), bar, content); body.appendChild(wrap); draw();
    OH.on('state', () => { if (wrap.isConnected) draw(); });
  };

  // ---------- Settings ----------
  N.settings = (body, ctx) => {
    let tab = (ctx.opt && ctx.opt.tab) || 'sync';
    const nav = h('nav', { class: 'snav' }), pane = h('div', { class: 'spane' }), wrap = h('div', { class: 'settings' }, nav, pane);
    { const oa = pane.append.bind(pane); pane.append = (...a) => oa(...a.filter((e) => e != null && e !== false)); }   // (empty slots are skipped)
    const tabs = [['sync', 'Sync and saves'], ['phosphor', 'Phosphor'], ['look', 'Appearance'], ['notify', 'Notifications'], ['about', 'About Onehub']];
    const panes = {
      sync() {
        const S = OH.sync, docs = OH.docs(), keys = Object.keys(OH.mirror), size = keys.reduce((a, k) => a + (OH.mirror[k] || '').length, 0);
        const msg = S.status === 'ok' ? 'Connected to your Radii apps. Every save is imported by itself, and changes go both ways.' : S.status === 'error' ? 'Not connected: ' + S.error : 'Connecting...';
        pane.append(h('h2', { text: 'Sync and saves' }), h('div', { class: 'status-card ' + S.status }, h('i'), h('div', {}, h('b', { text: S.status === 'ok' ? 'In sync' : S.status === 'error' ? 'Problem' : 'Connecting' }), h('small', { text: msg }))),
          h('div', { class: 'stats' }, h('div', {}, h('b', { text: keys.length }), h('small', { text: 'saves kept' })), h('div', {}, h('b', { text: docs.length }), h('small', { text: 'documents' })), h('div', {}, h('b', { text: OH.kb(size) }), h('small', { text: 'in Onehub' })), h('div', {}, h('b', { text: st.lastSync ? OH.ago(st.lastSync) : 'never' }), h('small', { text: 'last update' }))),
          row('Import now', 'Look at every Radii app again (it also happens every 30 seconds and the moment an app saves).', h('button', { class: 'pill pri', onclick: async (e) => { e.currentTarget.disabled = true; await S.importAll(); show(); } }, 'Import now')),
          S.missing.length ? row('Bring ' + S.missing.length + ' save' + (S.missing.length === 1 ? '' : 's') + ' back', 'Onehub has saves that your Radii apps in this browser do not. Put them back (for example in a new browser).', h('button', { class: 'pill', onclick: async (e) => { e.currentTarget.disabled = true; const n = await S.restore(); alert(n + ' saves are back in your Radii apps.'); show(); } }, 'Bring back')) : null,
          row('Download a backup', 'One file with every save and your Onehub notes and apps.', h('button', { class: 'pill', onclick: () => { const blob = new Blob([JSON.stringify(S.backupData())], { type: 'application/json' }), a = h('a', { href: URL.createObjectURL(blob), download: 'onehub-' + new Date().toISOString().slice(0, 10) + '.onehub' }); document.body.appendChild(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 800); } }, 'Download')),
          row('Restore from a backup', 'Pick a .onehub file. Its saves go into Onehub and back into your Radii apps.', h('label', { class: 'pill' }, 'Choose file', h('input', { type: 'file', accept: '.onehub,application/json', hidden: true, onchange: async (e) => { const f = e.target.files[0]; if (!f) return; try { const n = await S.importBackup(JSON.parse(await f.text()), true); alert(n + ' saves restored.'); show(); } catch (err) { alert(err.message); } } }))));
      },
      phosphor() {
        const P = OH.phos; pane.append(h('h2', { text: 'Phosphor' }));
        if (P.status === 'in') {
          pane.append(h('div', { class: 'status-card ok' }, h('i'), h('div', {}, h('b', { text: 'Signed in as ' + (P.me.display || P.me.username) }), h('small', { text: P.unread ? P.unread + ' unread messages' : 'You are all caught up' }))));
          const acc = h('div', { class: 'agrid' }); P.loadAccounts().then(() => { acc.textContent = ''; (P.accounts || []).forEach((a) => acc.appendChild(h('div', { class: 'acard' }, h('span', { class: 'sq md letter', style: { background: 'linear-gradient(145deg,#fdba74,#ea580c)' }, text: (a.display || a.username).slice(0, 1).toUpperCase() }), h('div', { class: 'tx' }, h('b', { text: a.display || a.username }), h('small', { text: '@' + a.username })), h('button', { class: 'pill', onclick: async () => { try { await P.switchTo(a.id); show(); } catch (e) { alert(e.message); } } }, 'Switch')))); if (!(P.accounts || []).length) acc.appendChild(mut('This is the only account signed in on this device. Add more in Phosphor > Settings > Switch account.')); });
          pane.append(h('h3', { text: 'Accounts' }), acc, h('h3', { text: 'Your Phosphor themes' }));
          const th = h('div', { class: 'agrid' }); (P.themes || []).forEach((t) => th.appendChild(h('div', { class: 'acard' }, h('span', { class: 'swatch' }, t.c.slice(0, 5).map((c) => h('i', { style: { background: c } }))), h('div', { class: 'tx' }, h('b', { text: t.n || 'Theme' }), h('small', { text: 'CC0 theme' })), h('button', { class: 'pill', onclick: () => { st.theme.custom = { '--wall1': t.c[0], '--wall2': t.c[1], '--wall3': t.c[3] }; st.theme.accent = t.c[3]; st.theme.dark = true; st.theme.wall = 'pool'; st.phos.themeOn = t.n; OH.saveNow(); OH.applyLook(); OH.renderHome(); } }, 'Use in Onehub')))); if (!(P.themes || []).length) th.appendChild(mut('No custom themes yet. Make one in Phosphor > Settings > Appearance.')); pane.append(th, row('Open Phosphor', 'Chat in a Onehub window', h('button', { class: 'pill pri', onclick: () => OH.open('phosphor') }, 'Open')));
        } else if (P.status === 'out') pane.append(h('div', { class: 'status-card'}, h('i'), h('div', {}, h('b', { text: 'Not signed in' }), h('small', { text: 'Sign in to Phosphor and Onehub imports your account, themes and unread messages.' }))), h('button', { class: 'pill pri', onclick: () => OH.open('phosphor') }, 'Sign in to Phosphor'));
        else pane.append(h('div', { class: 'status-card error' }, h('i'), h('div', {}, h('b', { text: 'Phosphor is not connected yet' }), h('small', { text: (OH.isHub ? 'Phosphor needs its Onehub update (a one-time deploy) before Onehub can read your account. ' : 'Phosphor can only be read from onehub.radii-office.com. ') + (P.error ? '(' + P.error + ')' : '') }))), h('button', { class: 'pill', onclick: () => P.poll().then(show) }, 'Try again'));
      },
      look() {
        pane.append(h('h2', { text: 'Appearance' }), h('h3', { text: 'Wallpaper' }));
        const g = h('div', { class: 'walls' }); Object.keys(OH.WALLS).forEach((k) => g.appendChild(h('button', { class: 'wp w-' + k + (st.theme.wall === k && !st.theme.custom ? ' on' : ''), onclick: () => { st.theme.wall = k; st.theme.custom = null; OH.saveNow(); OH.applyLook(); show(); } }, h('span', { text: OH.WALLS[k] })))); pane.append(g);
        pane.append(h('h3', { text: 'Accent color' })); const sws = h('div', { class: 'accs' }); ['#06b6d4', '#f97316', '#2563eb', '#16a34a', '#e11d48', '#7c3aed'].forEach((c) => sws.appendChild(h('button', { class: st.theme.accent === c ? 'on' : '', style: { background: c }, 'aria-label': c, onclick: () => { st.theme.accent = c; OH.saveNow(); OH.applyLook(); show(); } }))); sws.appendChild(h('input', { type: 'color', value: st.theme.accent, oninput: (e) => { st.theme.accent = e.target.value; OH.save(); OH.applyLook(); } })); pane.append(sws,
          row('Dark mode', 'Darker panels and windows', sw(st.theme.dark, (v) => { st.theme.dark = v; OH.save(); OH.applyLook(); })), row('App names', 'Show the name under each icon', sw(st.theme.labels !== false, (v) => { st.theme.labels = v; OH.save(); OH.applyLook(); })), row('Home screen', 'Put the apps back in the default order and bring back removed ones', h('button', { class: 'pill', onclick: () => { st.installed = null; OH.saveNow(); OH.emit('state'); } }, 'Reset')));
      },
      notify() {
        pane.append(h('h2', { text: 'Notifications' }), row('Do not disturb', 'Collect notifications without banners', sw(st.dnd, (v) => { st.dnd = v; OH.save(); })));
        [['phosphor', 'Phosphor', 'Unread messages and mentions'], ['calendar', 'Hexa', 'Events today and starting soon'], ['tasks', 'Taskra', 'Tasks due and overdue'], ['clock', 'Clock', 'Timers and alarms'], ['sync', 'Sync', 'When saves are imported'], ['system', 'Onehub', 'App installs and news']].forEach(([k, t, d]) => pane.append(row(t, d, sw(st.notify[k] !== false, (v) => { st.notify[k] = v; OH.save(); }))));
        if ('Notification' in window) pane.append(row('Alerts outside Onehub', Notification.permission === 'granted' ? 'On: you get a system alert when Onehub is in the background' : 'Let your browser show system alerts', Notification.permission === 'granted' ? h('span', { class: 'mut sm', text: 'On' }) : h('button', { class: 'pill', onclick: () => Notification.requestPermission().then(show) }, 'Turn on')));
      },
      about() { pane.append(h('h2', { text: 'About Onehub' }), h('p', { class: 'lead', text: 'Onehub is a tablet on a website: all your Radii Office apps, your documents, your notifications and Phosphor in one place, so you never have to switch Radii sites again.' }), h('p', { class: 'mut', text: 'Your saves stay in your browser. Onehub keeps its own copy of them (and you can back them up to a file), and anything you change here changes in your Radii apps too. Onehub is free software released under the Unlicense.' }), h('p', { class: 'mut', text: 'Icons are from Vadivam (MIT). Radii Office icons by Radii Office.' })); }
    };
    function show() { nav.textContent = ''; tabs.forEach(([k, l]) => nav.appendChild(h('button', { class: tab === k ? 'on' : '', onclick: () => { tab = k; show(); } }, l))); pane.textContent = ''; panes[tab](); }
    body.appendChild(wrap); show(); N.settings.refresh = (b, opt) => { if (opt && opt.tab) tab = opt.tab; show(); };
    OH.on('sync-status', () => { if (wrap.isConnected && tab === 'sync') show(); });
  };

  // ---------- Notes ----------
  N.notes = (body) => {
    let cur = st.notes[0] ? st.notes[0].id : null;
    const list = h('div', { class: 'nlist' }), ed = h('div', { class: 'ned' }), wrap = h('div', { class: 'notes' }, list, ed);
    const draw = () => {
      list.textContent = ''; list.appendChild(h('button', { class: 'pill pri new', onclick: () => { const n = { id: OH.uid(), title: '', body: '', t: Date.now() }; st.notes.unshift(n); cur = n.id; OH.save(); draw(); } }, '+ New note'));
      st.notes.forEach((n) => list.appendChild(h('button', { class: 'nitem2' + (n.id === cur ? ' on' : ''), onclick: () => { cur = n.id; draw(); } }, h('b', { text: n.title || (n.body.split('\n')[0] || 'New note').slice(0, 40) }), h('small', { text: OH.ago(n.t) }))));
      ed.textContent = ''; const n = st.notes.find((x) => x.id === cur);
      if (!n) { ed.appendChild(mut('Make your first note.')); return; }
      const t = h('input', { class: 'ntitle', value: n.title, placeholder: 'Title', oninput: (e) => { n.title = e.target.value; n.t = Date.now(); OH.save(); } }), b = h('textarea', { class: 'nbody', placeholder: 'Write something...', oninput: (e) => { n.body = e.target.value; n.t = Date.now(); OH.save(); } }); b.value = n.body;
      ed.append(t, b, h('button', { class: 'ghost', onclick: () => { if (confirm('Delete this note?')) { st.notes = st.notes.filter((x) => x !== n); cur = st.notes[0] ? st.notes[0].id : null; OH.save(); draw(); } } }, 'Delete note'));
    };
    body.appendChild(wrap); draw();
  };

  // ---------- Calculator ----------
  N.calc = (body) => {
    let expr = '', shown = '0';
    const out = h('div', { class: 'cout' }, h('small'), h('b', { text: '0' })), pad = h('div', { class: 'cpad' });
    const fmt = (n) => (Number.isFinite(n) ? String(Math.round(n * 1e10) / 1e10) : 'Error');
    const upd = () => { out.firstChild.textContent = expr.replace(/\*/g, '×').replace(/\//g, '÷'); out.lastChild.textContent = shown; };
    const press = (k) => {
      if (k === 'C') { expr = ''; shown = '0'; }
      else if (k === '⌫') { expr = expr.slice(0, -1); shown = expr || '0'; }
      else if (k === '=') { try { if (!/^[0-9+\-*/().% ]+$/.test(expr)) throw 0; const v = Function('"use strict";return (' + expr.replace(/%/g, '/100') + ')')(); shown = fmt(v); expr = Number.isFinite(v) ? String(v) : ''; } catch (e) { shown = 'Error'; expr = ''; } }
      else { expr += k; shown = expr; }
      upd();
    };
    [['C', 'fn'], ['(', 'fn'], [')', 'fn'], ['/', 'op', '÷'], ['7'], ['8'], ['9'], ['*', 'op', '×'], ['4'], ['5'], ['6'], ['-', 'op', '−'], ['1'], ['2'], ['3'], ['+', 'op'], ['0'], ['.'], ['⌫', 'fn'], ['=', 'eq']].forEach(([k, c, l]) => pad.appendChild(h('button', { class: 'ck ' + (c || ''), onclick: () => press(k) }, l || k)));
    const wrap = h('div', { class: 'calc', tabindex: '0', onkeydown: (e) => { const k = e.key; if (/^[0-9+\-*/().%]$/.test(k)) press(k); else if (k === 'Enter' || k === '=') { e.preventDefault(); press('='); } else if (k === 'Backspace') press('⌫'); else if (k === 'Escape') press('C'); } }, out, pad);
    body.appendChild(wrap); upd(); setTimeout(() => wrap.focus(), 50);
  };

  // ---------- Clock ----------
  N.clock = (body) => {
    let tab = 'world', sw0 = 0, swRun = false, swAt = 0, tm = { left: 0, run: false, end: 0 }, iv = 0;
    const wrap = h('div', { class: 'clock' }), pane = h('div', { class: 'cpane' }), nav = h('div', { class: 'chips' });
    const pad2 = (n) => String(n).padStart(2, '0'), hms = (ms) => { const s = Math.floor(ms / 1000); return pad2(Math.floor(s / 3600)) + ':' + pad2(Math.floor(s / 60) % 60) + ':' + pad2(s % 60); };
    const zones = ['Local', 'America/New_York', 'America/Los_Angeles', 'Europe/London', 'Europe/Paris', 'Asia/Dubai', 'Asia/Kolkata', 'Asia/Tokyo', 'Australia/Sydney'];
    const views = {
      world() { const g = h('div', { class: 'zones' }); zones.forEach((z) => { const t = h('b'), d = h('small'); g.appendChild(h('div', { class: 'zone' }, h('div', {}, h('b', { text: z === 'Local' ? 'Here' : z.split('/')[1].replace('_', ' ') }), d), t)); const u = () => { const o = z === 'Local' ? {} : { timeZone: z }; t.textContent = new Date().toLocaleTimeString([], Object.assign({ hour: 'numeric', minute: '2-digit', second: '2-digit' }, o)); d.textContent = new Date().toLocaleDateString([], Object.assign({ weekday: 'short' }, o)); }; u(); t.dataset.u = '1'; t.update = u; }); pane.appendChild(g); iv = setInterval(() => pane.querySelectorAll('b[data-u]').forEach((t) => t.update()), 1000); },
      stopwatch() { const big = h('div', { class: 'big', text: hms(sw0) }), b = h('button', { class: 'pill pri' }, swRun ? 'Stop' : 'Start'), r = h('button', { class: 'pill', onclick: () => { sw0 = 0; swRun = false; swAt = 0; big.textContent = hms(0); b.textContent = 'Start'; } }, 'Reset'); b.onclick = () => { swRun = !swRun; if (swRun) swAt = Date.now() - sw0; b.textContent = swRun ? 'Stop' : 'Start'; }; pane.append(big, h('div', { class: 'cbtn' }, b, r)); iv = setInterval(() => { if (swRun) { sw0 = Date.now() - swAt; big.textContent = hms(sw0); } }, 100); },
      timer() { const mins = h('input', { type: 'number', min: 1, max: 600, value: 5 }), big = h('div', { class: 'big', text: hms(tm.run ? tm.end - Date.now() : tm.left || 300000) }), b = h('button', { class: 'pill pri' }, tm.run ? 'Cancel' : 'Start'); b.onclick = () => { if (tm.run) { tm.run = false; b.textContent = 'Start'; } else { tm.left = Math.max(1, +mins.value || 5) * 60000; tm.end = Date.now() + tm.left; tm.run = true; b.textContent = 'Cancel'; } }; pane.append(h('label', { class: 'frow' }, 'Minutes', mins), big, h('div', { class: 'cbtn' }, b)); iv = setInterval(() => { if (tm.run) { const l = tm.end - Date.now(); if (l <= 0) { tm.run = false; big.textContent = hms(0); b.textContent = 'Start'; OH.notify({ app: 'clock', title: 'Timer done', body: 'Your timer finished', key: 'timer:' + Date.now() }); } else big.textContent = hms(l); } }, 250); },
      alarms() { const time = h('input', { type: 'time', value: '07:30' }), lab = h('input', { type: 'text', placeholder: 'Label (optional)' }); pane.append(h('div', { class: 'frow' }, time, lab, h('button', { class: 'pill pri', onclick: () => { st.alarms.push({ id: OH.uid(), time: time.value, label: lab.value.trim(), on: true }); OH.save(); show(); } }, 'Add alarm'))); st.alarms.forEach((a) => pane.appendChild(h('div', { class: 'srow' }, h('div', {}, h('b', { text: a.time }), h('small', { text: a.label || 'Alarm' })), h('div', { class: 'ab' }, sw(a.on, (v) => { a.on = v; OH.save(); }), h('button', { class: 'ghost', onclick: () => { st.alarms = st.alarms.filter((x) => x !== a); OH.save(); show(); } }, 'Delete'))))); if (!st.alarms.length) pane.appendChild(mut('No alarms yet. Onehub rings (as a notification) at the time you pick, while it is open.')); }
    };
    function show() { clearInterval(iv); nav.textContent = ''; [['world', 'World'], ['stopwatch', 'Stopwatch'], ['timer', 'Timer'], ['alarms', 'Alarms']].forEach(([k, l]) => nav.appendChild(h('button', { class: tab === k ? 'on' : '', onclick: () => { tab = k; show(); } }, l))); pane.textContent = ''; views[tab](); }
    wrap.append(head('Clock'), nav, pane); body.appendChild(wrap); show();
  };

  // ---------- Sketch ----------
  N.paint = (body) => {
    let color = '#0891b2', size = 6, drawing = false, last = null;
    const cv = h('canvas', { class: 'sketch' }), wrap = h('div', { class: 'paint' }), tools = h('div', { class: 'ptools' });
    const fit = () => { const r = cv.getBoundingClientRect(); if (!r.width) return; const keep = cv.width ? cv.toDataURL() : null; cv.width = r.width * devicePixelRatio; cv.height = r.height * devicePixelRatio; const x = cv.getContext('2d'); x.fillStyle = '#fff'; x.fillRect(0, 0, cv.width, cv.height); if (keep) { const im = new Image(); im.onload = () => x.drawImage(im, 0, 0); im.src = keep; } };
    ['#0f172a', '#0891b2', '#f97316', '#e11d48', '#16a34a', '#7c3aed', '#ffffff'].forEach((c) => tools.appendChild(h('button', { class: 'dotc', style: { background: c }, 'aria-label': c, onclick: () => { color = c; } })));
    tools.append(h('input', { type: 'range', min: 2, max: 40, value: size, 'aria-label': 'Brush size', oninput: (e) => { size = +e.target.value; } }), h('button', { class: 'pill', onclick: () => { const x = cv.getContext('2d'); x.fillStyle = '#fff'; x.fillRect(0, 0, cv.width, cv.height); } }, 'Clear'), h('button', { class: 'pill', onclick: () => { cv.toBlob((b) => { const a = h('a', { href: URL.createObjectURL(b), download: 'sketch.png' }); document.body.appendChild(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 800); }); } }, 'Save PNG'));
    const pt = (e) => { const r = cv.getBoundingClientRect(); return [(e.clientX - r.left) * devicePixelRatio, (e.clientY - r.top) * devicePixelRatio]; };
    cv.addEventListener('pointerdown', (e) => { drawing = true; last = pt(e); cv.setPointerCapture(e.pointerId); }); cv.addEventListener('pointermove', (e) => { if (!drawing) return; const p = pt(e), x = cv.getContext('2d'); x.strokeStyle = color; x.lineWidth = size * devicePixelRatio; x.lineCap = x.lineJoin = 'round'; x.beginPath(); x.moveTo(last[0], last[1]); x.lineTo(p[0], p[1]); x.stroke(); last = p; }); ['pointerup', 'pointercancel'].forEach((t) => cv.addEventListener(t, () => { drawing = false; }));
    wrap.append(tools, cv); body.appendChild(wrap); setTimeout(fit, 60); new ResizeObserver(fit).observe(cv);
  };
})();
