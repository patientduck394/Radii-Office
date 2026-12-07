/* Onehub shell: the tablet itself. Status bar, home screen (a Today page and pages of squircle apps), dock, app windows, recents, notification shade. */
(function () {
  'use strict';
  const OH = window.OH, h = OH.h, st = OH.state;
  const SQ = 'url("data:image/svg+xml,%3Csvg xmlns=\'http://www.w3.org/2000/svg\' viewBox=\'0 0 100 100\'%3E%3Cpath d=\'M50 0C86 0 100 14 100 50S86 100 50 100 0 86 0 50 14 0 50 0z\'/%3E%3C/svg%3E")';
  document.documentElement.style.setProperty('--sq', SQ);
  // Vadivam icons (vadivam.js) by name; a raw path string still works
  const svg = (d, w) => '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="' + (w || 1.7) + '" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + ((window.OH_V || {})[d] || '<path d="' + d + '"/>') + '</svg>';
  OH.vi = (n, w) => svg(n, w);
  OH.svg = svg;
  const I = { bell: 'bell', home: 'house', recents: 'layers', tab: 'expand', sync: 'refresh-cw', moon: 'moon', x: 'x', refresh: 'refresh-cw' };
  OH.I = I;
  // ---------- apps ----------
  OH.defaultInstalled = () => ['files', 'store', 'settings'].concat(window.OH_CATALOG.map((a) => a.id), ['notes', 'calc', 'clock', 'paint']);
  OH.installedIds = () => st.installed || OH.defaultInstalled();
  OH.apps = () => { const web = st.web || [], ids = OH.installedIds(); return ids.map((id) => OH.findApp(id)).filter(Boolean).concat(web.filter((w) => !ids.includes(w.id))); };
  OH.install = (id) => { const l = OH.installedIds().slice(); if (!l.includes(id)) l.push(id); st.installed = l; OH.save(); OH.emit('state'); };
  OH.uninstall = (id) => { const a = OH.findApp(id); if (a && a.core) return; st.installed = OH.installedIds().filter((x) => x !== id); st.web = (st.web || []).filter((w) => w.id !== id); const w = wins.get(id); if (w) closeWin(id); OH.save(); OH.emit('state'); };
  OH.isInstalled = (id) => OH.installedIds().includes(id) || (st.web || []).some((w) => w.id === id);

  OH.iconEl = (a, cls) => {
    const box = h('span', { class: 'sq ' + (cls || '') });
    // apps without their own icon get the Polka Swimsuit look (Chlorine, Tangerine and friends): dots on a color, a white drawing with a dark glow
    const POLKA = OH.POLKA = { chlorine: ['#22d3ee', '#f0fdff', '#0a3a4a'], tangerine: ['#ff7a1a', '#fff1e3', '#4a1a03'], peach: ['#ff9f5a', '#fff5ec', '#5a2a0d'], sky: ['#38bdf8', '#f5fbff', '#0c2d48'], amber: ['#fb8c00', '#fff4e6', '#4a2400'] };
    const polka = (name) => { const p = POLKA[name] || POLKA.chlorine; box.classList.add('polka'); box.style.setProperty('--m', p[0]); box.style.setProperty('--mx', p[1]); box.style.setProperty('--mk', p[2]); };
    if (a.kind === 'native') { polka(a.polka); box.innerHTML = '<span class="vg">' + svg(a.vi, 1.7) + '</span>'; }
    else if (a.kind === 'web') { polka(a.polka || Object.keys(POLKA)[(a.name || '').length % 5]); box.classList.add('letter'); box.innerHTML = '<span class="vg">' + OH.esc((a.name || '?').slice(0, 1).toUpperCase()) + '</span>'; }
    else { if (a.plain) box.classList.add('plain'); const im = h('img', { src: a.icon, alt: '', draggable: 'false' }); im.onerror = () => { polka('sky'); box.classList.add('letter'); box.innerHTML = '<span class="vg">' + OH.esc(a.name.slice(0, 1)) + '</span>'; }; box.appendChild(im); }
    return box;
  };

  // ---------- the frame of the tablet ----------
  const root = document.getElementById('tablet');
  const wall = h('div', { id: 'wall' }, h('canvas', { id: 'bg-canvas' }), h('i', { class: 'b1' }), h('i', { class: 'b2' }), h('i', { class: 'b3' }));
  const clockEl = h('b', { id: 'tm' }), dateEl = h('span', { id: 'dt' });
  const syncDot = h('i', { id: 'syncdot', title: 'Sync' }), bellBadge = h('em', { class: 'bdg', hidden: true });
  const bell = h('button', { id: 'bell', 'aria-label': 'Notifications', onclick: () => toggleShade() }, h('span', { html: svg(I.bell) }), bellBadge);
  const batt = h('span', { id: 'batt' });
  const status = h('header', { id: 'status' }, h('div', { class: 'l', onclick: () => toggleShade() }, clockEl, dateEl), h('div', { class: 'r' }, syncDot, batt, bell));
  const screen = h('main', { id: 'screen' });
  const homeEl = h('section', { id: 'home' });
  const winsEl = h('div', { id: 'wins' });
  screen.append(homeEl);
  const dock = h('nav', { id: 'dock', 'aria-label': 'Dock' });
  const bar = h('footer', { id: 'bar' });
  const shade = h('aside', { id: 'shade', hidden: true });
  const switcher = h('div', { id: 'switcher', hidden: true });
  const banners = h('div', { id: 'banners' });
  const handle = h('div', { id: 'handle' });
  root.append(wall, status, screen, dock, bar, winsEl, handle, shade, switcher, banners);

  const tick = () => { const d = new Date(); clockEl.textContent = d.toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' }); dateEl.textContent = d.toLocaleDateString([], { weekday: 'short', month: 'short', day: 'numeric' }); };
  setInterval(tick, 5000); tick();
  if (navigator.getBattery) navigator.getBattery().then((b) => { const u = () => { batt.textContent = Math.round(b.level * 100) + '%' + (b.charging ? ' ⚡' : ''); }; u(); b.addEventListener('levelchange', u); b.addEventListener('chargingchange', u); }).catch(() => { });
  OH.on('sync-status', () => { const s = OH.sync.status; syncDot.className = s; syncDot.title = s === 'ok' ? 'Your saves are in sync' : s === 'error' ? 'Sync problem: ' + OH.sync.error : 'Connecting to your Radii apps...'; });
  const paintBadge = () => { const n = OH.unreadCount(); bellBadge.hidden = !n; bellBadge.textContent = n > 9 ? '9+' : n; };
  OH.on('notify', paintBadge); paintBadge();

  // ---------- looks ----------
  const WALLS = { pool: 'Pool', sunset: 'Sunset', night: 'Night', mono: 'Paper' };
  OH.WALLS = WALLS;
  OH.applyLook = () => {
    const t = st.theme; root.dataset.wall = t.wall; root.dataset.dark = t.dark ? '1' : ''; root.classList.toggle('nolabels', t.labels === false);
    document.documentElement.style.setProperty('--ac', t.accent || '#06b6d4'); const rgb = parseInt((t.accent || '#06b6d4').slice(1), 16); document.documentElement.style.setProperty('--ac-rgb', [(rgb >> 16) & 255, (rgb >> 8) & 255, rgb & 255].join(','));
    if (t.custom) { for (const k in t.custom) document.documentElement.style.setProperty(k, t.custom[k]); root.dataset.custom = '1'; } else { root.dataset.custom = ''; ['--wall1', '--wall2', '--wall3'].forEach((k) => document.documentElement.style.removeProperty(k)); }
  };

  // ---------- home: a Today page, then pages of apps ----------
  let page = 0;
  const pager = h('div', { id: 'pager' }), dots = h('div', { id: 'dots' });
  homeEl.append(pager, dots);
  function appButton(a, edit) {
    const b = h('button', { class: 'app', 'data-id': a.id, title: a.desc || a.name, onclick: () => { if (editing) return; openApp(a.id); } }, OH.iconEl(a), h('span', { class: 'nm', text: a.name }));
    const n = OH.badges[a.id]; if (n) b.appendChild(h('em', { class: 'bdg', text: n > 99 ? '99+' : n }));
    if (editing && !a.core) b.appendChild(h('i', { class: 'rm', title: 'Remove ' + a.name, onclick: (e) => { e.stopPropagation(); OH.uninstall(a.id); } }, '×'));
    let tm; b.addEventListener('pointerdown', () => { tm = setTimeout(() => { setEditing(true); }, 650); }); ['pointerup', 'pointerleave', 'pointercancel'].forEach((ev) => b.addEventListener(ev, () => clearTimeout(tm)));
    if (editing) { b.draggable = true; b.addEventListener('dragstart', (e) => { e.dataTransfer.setData('text/oh-app', a.id); }); b.addEventListener('dragover', (e) => e.preventDefault()); b.addEventListener('drop', (e) => { e.preventDefault(); const from = e.dataTransfer.getData('text/oh-app'); if (!from || from === a.id) return; const l = OH.installedIds().filter((x) => x !== from), i = l.indexOf(a.id); l.splice(i, 0, from); st.installed = l; OH.save(); render(); }); }
    return b;
  }
  let editing = false;
  const setEditing = (v) => { editing = v; root.classList.toggle('editing', v); render(); };
  function todayPage() {
    const ev = OH.todayEvents(), tasks = OH.dueTasks(), docs = OH.docs().slice(0, 4), P = OH.phos;
    const card = (title, ...kids) => h('section', { class: 'wd' }, h('h3', { text: title }), ...kids);
    const row = (a, t, s, fn) => h('button', { class: 'wrow', onclick: fn }, a ? OH.iconEl(a, 'xs') : null, h('span', {}, h('b', { text: t }), h('small', { text: s || '' })));
    const el = h('div', { class: 'today' },
      h('div', { class: 'hello' }, h('h1', { text: (() => { const hr = new Date().getHours(); return hr < 5 ? 'Good night' : hr < 12 ? 'Good morning' : hr < 18 ? 'Good afternoon' : 'Good evening'; })() }), h('p', { text: OH.sync.status === 'ok' ? 'Everything from your Radii apps is here.' : OH.sync.status === 'error' ? 'Could not reach your Radii apps yet.' : 'Connecting your Radii apps...' })),
      h('div', { class: 'wgrid' },
        card('Today', ev.length ? ev.slice(0, 4).map((e) => row(OH.findApp('hexa'), e.title, (e.time || 'All day'), () => openApp('hexa'))) : [h('p', { class: 'mut', text: 'No events today.' })], tasks.length ? row(OH.findApp('taskra'), tasks.length + ' task' + (tasks.length === 1 ? '' : 's') + ' to do', tasks[0].title, () => openApp('taskra')) : null),
        card('Recent documents', docs.length ? docs.map((d) => row(OH.findApp(d.app) || null, d.name, (OH.findApp(d.app) ? OH.findApp(d.app).name : d.app) + ' · ' + (d.modified ? OH.ago(d.modified) : 'new'), () => openApp(d.app, { file: d.id }))) : [h('p', { class: 'mut', text: 'Documents you make in any Radii app show up here.' })]),
        card('Phosphor', P.status === 'in' ? [row(OH.findApp('phosphor'), P.me ? (P.me.display || P.me.username) : 'Signed in', P.unread ? P.unread + ' unread' + (P.mentions ? ', ' + P.mentions + ' mentions' : '') : 'You are all caught up', () => openApp('phosphor'))] : [row(OH.findApp('phosphor'), P.status === 'out' ? 'Sign in to Phosphor' : 'Open Phosphor', P.status === 'blocked' ? 'Waiting for the Phosphor update' : 'Chat with your teams', () => openApp('phosphor'))]),
        card('Notifications', st.notifs.length ? st.notifs.slice(0, 3).map((n) => row(OH.findApp(n.app) || null, n.title, n.body, () => toggleShade(true))) : [h('p', { class: 'mut', text: 'Nothing new.' })])));
    return el;
  }
  function render() { 
    const apps = OH.apps(), W = pager.clientWidth || 900, H = pager.clientHeight || 600, cols = Math.max(3, Math.floor((W - 40) / 124)), rows = Math.max(2, Math.floor((H - 30) / 128)), per = cols * rows;
    pager.textContent = ''; dots.textContent = '';
    const pages = [h('div', { class: 'pg' }, todayPage())];
    for (let i = 0; i < apps.length; i += per) { const g = h('div', { class: 'pg' }, h('div', { class: 'grid', style: { gridTemplateColumns: 'repeat(' + cols + ', minmax(0, 1fr))' } }, apps.slice(i, i + per).map((a) => appButton(a)))); pages.push(g); }
    pages.forEach((p) => pager.appendChild(p));
    pages.forEach((_, i) => dots.appendChild(h('button', { class: i === page ? 'on' : '', 'aria-label': 'Page ' + (i + 1), onclick: () => { page = i; pager.scrollTo({ left: i * pager.clientWidth, behavior: 'smooth' }); } })));
    if (editing) dots.appendChild(h('button', { class: 'done', onclick: () => setEditing(false) }, 'Done'));
    requestAnimationFrame(() => { pager.scrollLeft = page * pager.clientWidth; });
    renderDock();
  }
  pager.addEventListener('scroll', () => { const p = Math.round(pager.scrollLeft / Math.max(1, pager.clientWidth)); if (p !== page) { page = p; [...dots.querySelectorAll('button:not(.done)')].forEach((d, i) => d.classList.toggle('on', i === p)); } });
  OH.renderHome = render;
  let rt; addEventListener('resize', () => { clearTimeout(rt); rt = setTimeout(render, 150); });
  ['state', 'badges', 'saves', 'phosphor', 'sync-status'].forEach((t) => OH.on(t, () => { clearTimeout(rt); rt = setTimeout(() => { if (!editing) render(); }, 200); }));

  // ---------- dock and bottom bar ----------
  function renderDock() {
    dock.textContent = '';
    const fav = (st.dock || ['files', 'writeout', 'phosphor', 'hexa', 'store']).map((id) => OH.findApp(id)).filter((a) => a && OH.isInstalled(a.id));
    const recent = [...wins.keys()].filter((id) => !fav.some((f) => f.id === id)).slice(-2).map((id) => OH.findApp(id)).filter(Boolean);
    fav.concat(recent).forEach((a) => { const b = h('button', { class: 'dk' + (wins.has(a.id) ? ' run' : '') + (current === a.id ? ' cur' : ''), title: a.name, onclick: () => openApp(a.id) }, OH.iconEl(a)); const n = OH.badges[a.id]; if (n) b.appendChild(h('em', { class: 'bdg', text: n })); dock.appendChild(b); });
  }
  const barBtn = (cls, ic, label, fn) => h('button', { class: cls, 'aria-label': label, title: label, onclick: fn, html: svg(ic) });
  const titleEl = h('span', { id: 'wtitle' });
  bar.append(barBtn('b-rec', I.recents, 'All open apps', () => toggleSwitcher()), h('button', { id: 'homebtn', 'aria-label': 'Home', title: 'Home', onclick: () => goHome() }, h('i')), titleEl, barBtn('b-tab', I.tab, 'Open this app in its own tab', () => { const w = wins.get(current); if (w && w.url) window.open(w.url, '_blank', 'noopener'); }));

  // ---------- windows ----------
  const wins = new Map(); let current = null;
  OH.wins = wins;
  function openApp(id, opt) {
    const a = OH.findApp(id); if (!a) return;
    opt = opt || {};
    if (a.kind === 'radii' || a.kind === 'web') {
      const url = OH.appUrl(a, opt.file);
      if (a.mode === 'tab') { window.open(url, '_blank', 'noopener'); return; }
      let w = wins.get(id);
      if (w && opt.file != null && w.file !== opt.file) { w.iframe.src = url; w.file = opt.file; w.url = url; }
      if (!w) {
        const iframe = h('iframe', { src: url, title: a.name, allow: 'clipboard-read; clipboard-write; fullscreen; autoplay; microphone; camera' });
        const el = h('div', { class: 'win' }, h('div', { class: 'wload' }, OH.iconEl(a, 'lg'), h('p', { text: 'Opening ' + a.name + '...' })), iframe);
        iframe.addEventListener('load', () => el.classList.add('ready'));
        winsEl.appendChild(el); w = { id, app: a, el, iframe, url, file: opt.file }; wins.set(id, w);
        if (wins.size > 8) { const old = [...wins.keys()].find((k) => k !== id && k !== current); if (old) closeWin(old); }
      }
      show(id);
    } else {
      let w = wins.get(id);
      if (!w) { const body = h('div', { class: 'nview' }); const el = h('div', { class: 'win native ready' }, body); winsEl.appendChild(el); w = { id, app: a, el, body, url: '' }; wins.set(id, w); (OH.native[id] || (() => { body.textContent = 'This app is not ready yet.'; }))(body, { app: a, open: openApp, opt }); }
      else if (OH.native[id] && OH.native[id].refresh) OH.native[id].refresh(w.body, opt);
      show(id);
    }
  }
  OH.open = openApp;
  function show(id) {
    wins.forEach((w) => { w.el.classList.toggle('on', w.id === id); });
    current = id; root.classList.add('inapp'); homeEl.classList.add('hide'); titleEl.textContent = wins.get(id).app.name; bar.classList.add('app'); closeShade(); closeSwitcher(); renderDock(); hOpen = false; renderHandle(); if (window.VidaBg) VidaBg.pulse();
    const w = wins.get(id); if (w.iframe) try { w.iframe.focus(); } catch (e) { /* ok */ }
  }
  function goHome() { current = null; wins.forEach((w) => w.el.classList.remove('on')); root.classList.remove('inapp'); homeEl.classList.remove('hide'); titleEl.textContent = ''; bar.classList.remove('app'); closeShade(); closeSwitcher(); renderDock(); }
  function closeWin(id) { const w = wins.get(id); if (!w) return; w.el.remove(); wins.delete(id); if (current === id) goHome(); else renderDock(); renderSwitcher(); }
  OH.goHome = goHome; OH.closeWin = closeWin;

  // ---------- the Back handle: a small tab at the edge of an open app. Back goes to the home screen; it opens into Apps, Alerts and Open in a tab; drag the orange bead sideways ----------
  let hOpen = false, hx = 0.5;
  function renderHandle() {
    handle.textContent = ''; handle.classList.toggle('open', hOpen);
    const mk = (cls, ic, label, fn) => h('button', { class: cls, title: label, 'aria-label': label, onclick: (e) => { e.stopPropagation(); fn(); } }, h('span', { html: svg(ic, 2.2) }), h('b', { text: label }));
    handle.append(
      h('button', { class: 'hb back', title: 'Back to the home screen', 'aria-label': 'Back', onclick: (e) => { e.stopPropagation(); hOpen = false; goHome(); } }, h('span', { html: svg('arrow-left', 2.2) }), h('b', { text: 'Back' })),
      h('div', { class: 'hmore' },
        mk('hb', I.recents, 'Apps', () => { hOpen = false; renderHandle(); toggleSwitcher(); }),
        mk('hb', I.bell, 'Alerts', () => { hOpen = false; renderHandle(); toggleShade(); }),
        mk('hb', I.tab, 'In a tab', () => { const w = wins.get(current); if (w && w.url) window.open(w.url, '_blank', 'noopener'); })),
      h('button', { class: 'hgrip', title: hOpen ? 'Close' : 'More', 'aria-label': 'More', onclick: (e) => { e.stopPropagation(); hOpen = !hOpen; renderHandle(); } }, h('i')));
    handle.style.left = (hx * 100) + '%';
  }
  { let dragging = false, x0 = 0, hx0 = 0, moved = false; handle.addEventListener('pointerdown', (e) => { if (!e.target.closest('.hgrip')) return; dragging = true; moved = false; x0 = e.clientX; hx0 = hx; }); handle.addEventListener('pointermove', (e) => { if (!dragging) return; const dx = e.clientX - x0; if (Math.abs(dx) > 4 && !moved) { moved = true; try { handle.setPointerCapture(e.pointerId); } catch (err) { /* ok */ } } hx = Math.max(0.12, Math.min(0.88, hx0 + dx / innerWidth)); handle.style.left = (hx * 100) + '%'; }); handle.addEventListener('pointerup', (e) => { dragging = false; if (moved) { e.stopPropagation(); const g = handle.querySelector('.hgrip'); if (g) { g.addEventListener('click', (ev) => ev.stopImmediatePropagation(), { capture: true, once: true }); } } }); }
  renderHandle();
  document.addEventListener('pointerdown', (e) => { if (hOpen && !handle.contains(e.target)) { hOpen = false; renderHandle(); } }, true);

  // ---------- recents ----------
  function renderSwitcher() {
    switcher.textContent = '';
    const list = [...wins.values()];
    switcher.append(h('div', { class: 'sw-top' }, h('b', { text: 'Open apps' }), list.length ? h('button', { onclick: () => { [...wins.keys()].forEach(closeWin); closeSwitcher(); } }, 'Close all') : null));
    if (!list.length) switcher.appendChild(h('p', { class: 'mut', text: 'No apps are open.' }));
    const row = h('div', { class: 'sw-row' }); list.forEach((w) => row.appendChild(h('div', { class: 'sw-card' + (w.id === current ? ' cur' : ''), onclick: () => openApp(w.id) }, OH.iconEl(w.app, 'lg'), h('b', { text: w.app.name }), h('button', { class: 'sw-x', 'aria-label': 'Close ' + w.app.name, onclick: (e) => { e.stopPropagation(); closeWin(w.id); } }, '×')))); switcher.appendChild(row);
    switcher.onclick = (e) => { if (e.target === switcher) closeSwitcher(); };
  }
  function toggleSwitcher() { if (switcher.hidden) { renderSwitcher(); switcher.hidden = false; closeShade(); } else closeSwitcher(); }
  function closeSwitcher() { switcher.hidden = true; }

  // ---------- notification shade ----------
  function renderShade() {
    shade.textContent = '';
    const tile = (cls, ic, label, on, fn) => h('button', { class: 'qt' + (on ? ' on' : ''), onclick: fn }, h('span', { html: svg(ic) }), h('small', { text: label }));
    shade.append(
      h('div', { class: 'sh-top' }, h('h2', { text: 'Notifications' }), h('div', {}, st.notifs.length ? h('button', { class: 'sh-clear', onclick: () => OH.clearNotifs() }, 'Clear all') : null, h('button', { class: 'sh-close', 'aria-label': 'Close', onclick: closeShade, html: svg(I.x) }))),
      h('div', { class: 'qts' }, tile('', I.sync, 'Sync now', false, async () => { await OH.sync.importAll(); renderShade(); }), tile('', I.moon, 'Do not disturb', st.dnd, () => { st.dnd = !st.dnd; OH.save(); renderShade(); }), tile('', I.moon, 'Dark', st.theme.dark, () => { st.theme.dark = !st.theme.dark; OH.save(); OH.applyLook(); renderShade(); }), tile('', I.bell, 'Alerts', 'Notification' in window && Notification.permission === 'granted', () => { if ('Notification' in window) Notification.requestPermission().then(renderShade); })));
    const list = h('div', { class: 'nl' });
    if (!st.notifs.length) list.appendChild(h('p', { class: 'mut big', text: 'You are all caught up!' }));
    st.notifs.slice(0, 40).forEach((n) => { const a = OH.findApp(n.app); list.appendChild(h('div', { class: 'nitem' + (n.read ? '' : ' new'), onclick: () => { n.read = true; OH.save(); openApp(n.open || n.app); } }, a ? OH.iconEl(a, 'xs') : h('span', { class: 'sq xs letter', style: { background: 'linear-gradient(145deg,#94a3b8,#475569)' }, text: 'i' }), h('div', { class: 'tx' }, h('b', { text: n.title }), h('small', { text: n.body })), h('time', { text: OH.ago(n.t) }), h('button', { class: 'nx', 'aria-label': 'Dismiss', onclick: (e) => { e.stopPropagation(); st.notifs = st.notifs.filter((x) => x !== n); OH.save(); OH.emit('notify', null); renderShade(); }, html: svg(I.x) }))); });
    shade.appendChild(list);
  }
  function toggleShade(force) { if (shade.hidden || force) { renderShade(); shade.hidden = false; closeSwitcher(); OH.markRead(); } else closeShade(); }
  function closeShade() { shade.hidden = true; }
  OH.on('notify', () => { if (!shade.hidden) renderShade(); });
  document.addEventListener('pointerdown', (e) => { if (!shade.hidden && !shade.contains(e.target) && !status.contains(e.target)) closeShade(); }, true);
  // swipe down from the top opens the shade
  let sy = null; status.addEventListener('pointerdown', (e) => { sy = e.clientY; }); addEventListener('pointerup', (e) => { if (sy != null && e.clientY - sy > 40) toggleShade(true); sy = null; });

  // ---------- banners ----------
  OH.on('notify', (n) => { if (!n || st.dnd) return; const a = OH.findApp(n.app); const b = h('div', { class: 'banner', onclick: () => { b.remove(); openApp(n.open || n.app); } }, a ? OH.iconEl(a, 'xs') : h('span', { class: 'sq xs letter', style: { background: 'linear-gradient(145deg,#22d3ee,#0891b2)' }, text: 'O' }), h('div', {}, h('b', { text: n.title }), h('small', { text: n.body }))); banners.appendChild(b); setTimeout(() => b.classList.add('in'), 20); setTimeout(() => { b.classList.remove('in'); setTimeout(() => b.remove(), 400); }, 5200); });

  addEventListener('keydown', (e) => { if (e.key === 'Escape') { if (!shade.hidden) closeShade(); else if (!switcher.hidden) closeSwitcher(); else if (editing) setEditing(false); else if (current && !/INPUT|TEXTAREA/.test((e.target.tagName || ''))) goHome(); } });
  homeEl.addEventListener('pointerdown', (e) => { if (editing && e.target === homeEl) setEditing(false); });
  OH.start = () => { OH.applyLook(); render(); };
})();
