// Humidnotes: notebooks, notes and a live Keydown editor. Everything is kept in this browser (localStorage), nothing is sent anywhere.
(() => {
  'use strict';
  const $ = (s, r = document) => r.querySelector(s);
  const KEY = 'hn-data';
  const COLORS = ['#00e5ff', '#ff9b3d', '#5eeab5', '#ff6b8b', '#b58cff', '#ffd23d', '#6aa8ff', '#9aa7b4'];
  const uid = () => Date.now().toString(36) + Math.random().toString(36).slice(2, 7);
  const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

  // ---------- icons (own line drawings) ----------
  const P = {
    note: 'M6 3h9l4 4v14H6zM14 3v5h5M9 12h7M9 16h7', book: 'M5 4h12a2 2 0 0 1 2 2v14H7a2 2 0 0 1-2-2zM5 18a2 2 0 0 1 2-2h12', pin: 'M9 3h6l-1 6 3 3v2H7v-2l3-3zM12 14v7', trash: 'M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13M10 11v6M14 11v6',
    search: 'M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14zM16 16l5 5', plus: 'M12 5v14M5 12h14', tag: 'M4 4h8l8 8-8 8-8-8zM8.5 8.5h.01', theme: 'M12 3a9 9 0 1 0 9 9c-5 0-9-4-9-9z', down: 'M12 4v11M7 11l5 5 5-5M5 20h14', up: 'M12 16V5M7 9l5-5 5 5M5 20h14',
    eye: 'M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12zM12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6z', edit: 'M4 20h4L19 9l-4-4L4 16zM13 7l4 4', split: 'M4 5h16v14H4zM12 5v14', back: 'M14 6l-6 6 6 6', more: 'M5 12h.01M12 12h.01M19 12h.01', style: 'M12 3l2.5 6L21 10l-5 4.5L17.5 21 12 17.5 6.5 21 8 14.5 3 10l6.5-1z',
    copy: 'M8 8h11v12H8zM5 16V4h11', print: 'M7 9V3h10v6M7 17H4v-7h16v7h-3M7 14h10v7H7z', x: 'M6 6l12 12M18 6L6 18', check: 'M5 12l4 4 10-10', restore: 'M4 12a8 8 0 1 0 3-6.2M4 4v5h5', folder: 'M3 6h6l2 2h10v11H3z', hash: 'M9 4L7 20M17 4l-2 16M4 9h16M3 15h16',
  };
  const ico = (n, s = 18) => '<svg width="' + s + '" height="' + s + '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="' + P[n] + '"/></svg>';

  // ---------- storage ----------
  let mem = null;
  const WELCOME = `# Welcome to Humidnotes!

Every note here is written in **Keydown**, so a few typed tags turn into formatting. Look at the left side to see how this note is written!

## Try these

* **bold**, *italic* and \`code\`
* #C#a cyan highlight## and #Y#a yellow gel underline#_
* #R.lacquer(a glossy lacquer lens) and #O.papercut(cut paper)
* chips: %prism.12(Ocean) %jelly.AQ(Aqua) %milk.G(Emerald) %game.amber(Gold) %sea.pink(Blossom)

> Use the **Style** button above the editor to insert highlights and chips without remembering the tags.

-# Notes save by themselves, right in this browser. Use the backup button in the sidebar to keep a copy!
`;
  function fresh() {
    const nb = { id: uid(), name: 'My notes', color: COLORS[0] }, now = Date.now();
    return { v: 1, notebooks: [nb], notes: [{ id: uid(), title: 'Welcome to Humidnotes', body: WELCOME, nb: nb.id, tags: ['welcome'], pinned: true, created: now, updated: now, trashed: 0 }], ui: { view: 'all', tag: '', q: '', sel: '', mode: 'split', sort: 'updated' } };
  }
  function load() {
    try { const t = localStorage.getItem(KEY); if (t) { const d = JSON.parse(t); if (d && Array.isArray(d.notes)) { d.ui = Object.assign({ view: 'all', tag: '', q: '', sel: '', mode: 'split', sort: 'updated' }, d.ui); return d; } } } catch (e) { /* start fresh */ }
    return fresh();
  }
  let S = load();
  let saveT = 0;
  function save() {
    clearTimeout(saveT);
    saveT = setTimeout(() => { try { localStorage.setItem(KEY, JSON.stringify(S)); } catch (e) { toast('This browser is full or blocks storage. Export a backup!'); } }, 250);
  }
  const theme = () => document.documentElement.getAttribute('data-theme');
  function setTheme(t) { document.documentElement.setAttribute('data-theme', t); try { localStorage.setItem('hn-theme', t); } catch (e) { /* ok */ } const m = document.querySelector('meta[name=theme-color]'); if (m) m.content = { poolside: '#05303a', dark: '#2b2d31', light: '#f2f3f5' }[t]; scheduleView(); }

  // ---------- helpers ----------
  const note = (id) => S.notes.find((n) => n.id === id);
  const nbOf = (id) => S.notebooks.find((b) => b.id === id);
  const titleOf = (n) => n.title.trim() || (n.body.split('\n').map((l) => l.replace(/^[#>*\-\s]+/, '').trim()).find(Boolean) || 'Untitled').slice(0, 60);
  function plain(body) { return body.replace(/\{\{[^}]*\}\}/g, '').replace(/%[a-z]+\.[A-Za-z0-9]+\(([^)]*)\)/g, '$1').replace(/#[A-Z]{1,2}\.[a-z]+\(([^)]*)\)/g, '$1').replace(/#[A-Z]{1,2}#([^#]*)#[#_~=\]\-]?/g, '$1').replace(/^[#>*\-\s]+/gm, '').replace(/[*`_]/g, '').replace(/\s+/g, ' ').trim(); }
  function ago(t) { const s = (Date.now() - t) / 1000; if (s < 60) return 'just now'; if (s < 3600) return Math.floor(s / 60) + ' min ago'; if (s < 86400) return Math.floor(s / 3600) + ' h ago'; const d = new Date(t); return d.toLocaleDateString(undefined, { month: 'short', day: 'numeric', year: d.getFullYear() === new Date().getFullYear() ? undefined : 'numeric' }); }
  function toast(m) { const t = document.createElement('div'); t.className = 'toast'; t.textContent = m; document.body.append(t); setTimeout(() => t.remove(), 2600); }
  function visible() {
    const q = S.ui.q.trim().toLowerCase(), v = S.ui.view;
    let r = S.notes.filter((n) => (v === 'trash' ? n.trashed : !n.trashed));
    if (v === 'pinned') r = r.filter((n) => n.pinned);
    else if (v.startsWith('nb:')) r = r.filter((n) => n.nb === v.slice(3));
    if (S.ui.tag) r = r.filter((n) => n.tags.includes(S.ui.tag));
    if (q) r = r.filter((n) => (n.title + '\n' + n.body + '\n' + n.tags.join(' ')).toLowerCase().includes(q));
    const k = S.ui.sort;
    r.sort((a, b) => (b.pinned - a.pinned) || (k === 'title' ? titleOf(a).localeCompare(titleOf(b)) : k === 'created' ? b.created - a.created : b.updated - a.updated));
    return r;
  }
  const allTags = () => { const m = {}; S.notes.filter((n) => !n.trashed).forEach((n) => n.tags.forEach((t) => { m[t] = (m[t] || 0) + 1; })); return Object.entries(m).sort((a, b) => b[1] - a[1]).map((x) => x[0]); };

  // ---------- popups ----------
  const layer = $('#layer');
  function closeAll() { layer.innerHTML = ''; }
  function pop(anchor, html, onClick, w) {
    closeAll();
    const el = document.createElement('div'); el.className = 'pop'; el.innerHTML = html; if (w) el.style.width = w + 'px'; layer.append(el);
    const r = anchor.getBoundingClientRect(), pw = el.offsetWidth, ph = el.offsetHeight;
    el.style.left = Math.max(8, Math.min(innerWidth - pw - 8, r.left)) + 'px';
    el.style.top = (r.bottom + 6 + ph > innerHeight ? Math.max(8, r.top - ph - 6) : r.bottom + 6) + 'px';
    el.addEventListener('click', (e) => { const b = e.target.closest('[data-a]'); if (b) onClick(b.dataset.a, b, el); });
    return el;
  }
  document.addEventListener('mousedown', (e) => { if (layer.firstChild && !e.target.closest('.pop, .shade, [data-keep]')) closeAll(); });
  function modal(html, wide) {
    closeAll();
    const sh = document.createElement('div'); sh.className = 'shade'; sh.innerHTML = '<div class="modal' + (wide ? ' wide' : '') + '" role="dialog" aria-modal="true">' + html + '</div>'; layer.append(sh);
    sh.addEventListener('mousedown', (e) => { if (e.target === sh) closeAll(); });
    return sh;
  }
  function ask(title, label, value, ok) {
    const sh = modal('<h3>' + esc(title) + '</h3><input type="text" id="mi" value="' + esc(value || '') + '" aria-label="' + esc(label) + '" maxlength="80"><div class="row"><button class="btn" data-x>Cancel</button><button class="btn pri" data-ok>OK</button></div>');
    const i = $('#mi', sh); i.focus(); i.select();
    const go = () => { const v = i.value.trim(); if (v) { closeAll(); ok(v); } };
    sh.addEventListener('click', (e) => { if (e.target.closest('[data-x]')) closeAll(); if (e.target.closest('[data-ok]')) go(); });
    i.addEventListener('keydown', (e) => { if (e.key === 'Enter') go(); if (e.key === 'Escape') closeAll(); });
  }
  function confirmBox(title, text, label, ok) {
    const sh = modal('<h3>' + esc(title) + '</h3><p>' + esc(text) + '</p><div class="row"><button class="btn" data-x>Cancel</button><button class="btn pri" data-ok>' + esc(label) + '</button></div>');
    sh.addEventListener('click', (e) => { if (e.target.closest('[data-x]')) closeAll(); if (e.target.closest('[data-ok]')) { closeAll(); ok(); } });
  }

  // ---------- views ----------
  const app = $('#app');
  function pane(p) { app.dataset.pane = p; }
  function renderNav() {
    const live = S.notes.filter((n) => !n.trashed), v = S.ui.view;
    const it = (id, icon, name, n, dot) => '<button class="item' + (v === id && !S.ui.tag ? ' on' : '') + '" data-v="' + id + '">' + (dot ? '<span class="dot" style="background:' + dot + '"></span>' : ico(icon)) + '<span>' + esc(name) + '</span><span class="n">' + n + '</span></button>';
    const tags = allTags();
    $('#nav').innerHTML = '<div class="brand"><img src="favicon.svg" alt="">Humidnotes</div>' +
      '<div style="padding:0 12px 8px"><button class="btn pri" style="width:100%" data-a="new">' + ico('plus') + 'New note</button></div>' +
      '<div class="scroll">' + it('all', 'note', 'All notes', live.length) + it('pinned', 'pin', 'Pinned', live.filter((n) => n.pinned).length) +
      '<div class="sec"><span>Notebooks</span><button class="btn sm ico" data-a="newnb" title="New notebook" aria-label="New notebook">' + ico('plus', 14) + '</button></div>' +
      S.notebooks.map((b) => it('nb:' + b.id, 'book', b.name, live.filter((n) => n.nb === b.id).length, b.color)).join('') +
      (tags.length ? '<div class="sec"><span>Tags</span></div><div class="tagrow">' + tags.map((t) => '<button class="tag' + (S.ui.tag === t ? ' on' : '') + '" data-t="' + esc(t) + '">' + esc(t) + '</button>').join('') + '</div>' : '') +
      it('trash', 'trash', 'Trash', S.notes.filter((n) => n.trashed).length) + '</div>' +
      '<div class="navfoot"><button class="btn sm" data-a="theme">' + ico('theme', 15) + 'Theme</button><button class="btn sm" data-a="backup">' + ico('down', 15) + 'Backup</button><button class="btn sm" data-a="import">' + ico('up', 15) + 'Import</button></div>';
  }
  function viewName() {
    const v = S.ui.view; if (S.ui.tag) return 'Tag: ' + S.ui.tag;
    if (v === 'all') return 'All notes'; if (v === 'pinned') return 'Pinned'; if (v === 'trash') return 'Trash';
    const b = nbOf(v.slice(3)); return b ? b.name : 'Notebook';
  }
  function renderList() {
    const rows = visible(), v = S.ui.view;
    $('#list').innerHTML = '<div class="lhead"><div class="row"><button class="btn ico back" data-a="tonav" aria-label="Notebooks">' + ico('back') + '</button><h2>' + esc(viewName()) + '</h2>' +
      (v.startsWith('nb:') ? '<button class="btn sm ico" data-a="nbmenu" aria-label="Notebook options">' + ico('more') + '</button>' : '') + (v === 'trash' ? '<button class="btn sm danger" data-a="empty">Empty</button>' : '<button class="btn sm ico pri" data-a="new" aria-label="New note" title="New note (Ctrl+N)">' + ico('plus') + '</button>') + '</div>' +
      '<div class="row"><div class="search" style="flex:1">' + ico('search', 16) + '<input type="search" id="q" placeholder="Search notes" value="' + esc(S.ui.q) + '" aria-label="Search notes"></div>' +
      '<select id="sort" style="width:auto" aria-label="Sort notes"><option value="updated">Recent</option><option value="created">Created</option><option value="title">Title</option></select></div></div>' +
      '<div class="scroll" id="cards">' + (rows.length ? rows.map(card).join('') : '<div class="empty"><b>' + (S.ui.q ? 'Nothing found' : v === 'trash' ? 'Trash is empty' : 'No notes yet') + '</b>' + (S.ui.q ? 'Try other words.' : v === 'trash' ? 'Deleted notes wait here.' : 'Press New note to start writing!') + '</div>') + '</div>';
    $('#sort').value = S.ui.sort;
  }
  function card(n) {
    const b = nbOf(n.nb);
    return '<button class="card' + (S.ui.sel === n.id ? ' on' : '') + '" data-n="' + n.id + '"><div class="t">' + (n.pinned ? '<span style="color:var(--accent)">' + ico('pin', 14) + '</span>' : '') + '<span>' + esc(titleOf(n)) + '</span></div><div class="p">' + esc(plain(n.body).slice(0, 220) || 'Empty note') + '</div><div class="m">' + (b ? '<span class="nbp"><i style="background:' + b.color + '"></i>' + esc(b.name) + '</span>' : '') + '<span>' + ago(n.updated) + '</span>' + n.tags.slice(0, 3).map((t) => '<span>#' + esc(t) + '</span>').join('') + '</div></button>';
  }
  let viewT = 0, viewTok = 0;
  function scheduleView() { clearTimeout(viewT); viewT = setTimeout(renderPreview, 260); }
  async function renderPreview() {
    const n = note(S.ui.sel), box = $('#pv'); if (!n || !box) return;
    const tok = ++viewTok;
    try {
      if (!window.KdLite) throw new Error('no engine');
      const out = await window.KdLite.render(n.body);
      if (tok !== viewTok) return;
      box.replaceChildren(out);
      try { window.KdLite.adapt(out); } catch (e) { /* colors stay */ }
    } catch (e) { if (tok === viewTok) box.innerHTML = '<pre style="white-space:pre-wrap">' + esc(n.body) + '</pre>'; }
  }
  const words = (t) => (t.trim() ? t.trim().split(/\s+/).length : 0);
  function renderEditor(focus) {
    const n = note(S.ui.sel), ed = $('#ed');
    if (!n) { ed.innerHTML = '<div class="none"><div><img src="favicon.svg" alt=""><b>Pick a note</b>or press Ctrl+N to write a new one!</div></div>'; return; }
    const tr = n.trashed, m = S.ui.mode;
    ed.innerHTML = '<div class="ehead"><button class="btn ico back" data-a="tolist" aria-label="Notes">' + ico('back') + '</button><input class="title" id="title" type="text" placeholder="Untitled" maxlength="120" value="' + esc(n.title) + '" aria-label="Title"' + (tr ? ' disabled' : '') + '>' +
      '<div class="seg" role="group" aria-label="View"><button data-m="edit" class="' + (m === 'edit' ? 'on' : '') + '" title="Write">' + ico('edit', 15) + '</button><button data-m="split" class="' + (m === 'split' ? 'on' : '') + '" title="Write and preview">' + ico('split', 15) + '</button><button data-m="view" class="' + (m === 'view' ? 'on' : '') + '" title="Preview">' + ico('eye', 15) + '</button></div>' +
      (tr ? '<button class="btn sm pri" data-a="restore">' + ico('restore', 15) + 'Restore</button><button class="btn sm danger" data-a="purge">Delete forever</button>' : '<button class="btn sm ico' + (n.pinned ? ' on' : '') + '" data-a="pin" title="Pin" aria-label="Pin">' + ico('pin', 16) + '</button><button class="btn sm ico" data-a="more" aria-label="More">' + ico('more', 16) + '</button>') + '</div>' +
      '<div class="meta"><select id="nbsel" aria-label="Notebook"' + (tr ? ' disabled' : '') + '>' + S.notebooks.map((b) => '<option value="' + b.id + '"' + (b.id === n.nb ? ' selected' : '') + '>' + esc(b.name) + '</option>').join('') + '</select><div class="chips" id="chips">' + n.tags.map((t) => '<span class="chip">' + esc(t) + (tr ? '' : '<button data-rt="' + esc(t) + '" aria-label="Remove tag">' + ico('x', 11) + '</button>') + '</span>').join('') + (tr ? '' : '<input class="tagin" id="tagin" type="text" placeholder="Add tag" maxlength="24" aria-label="Add tag">') + '</div></div>' +
      (tr ? '' : '<div class="tools" role="toolbar" aria-label="Formatting"><button data-f="h1" title="Heading">H</button><button data-f="b" title="Bold (Ctrl+B)"><b>B</b></button><button data-f="i" title="Italic (Ctrl+I)"><i>I</i></button><button data-f="code" title="Code">&lt;/&gt;</button><span class="sepv"></span><button data-f="ul" title="Bullet list">' + ico('hash', 15) + '</button><button data-f="quote" title="Quote">&gt;</button><button data-f="sub" title="Subtext">-#</button><span class="sepv"></span><button data-f="style" data-keep title="Highlights and chips">' + ico('style', 15) + 'Style</button></div>') +
      '<div class="panes" data-mode="' + m + '"><div class="src"><textarea id="body" spellcheck="true" placeholder="Write in Keydown..." aria-label="Note"' + (tr ? ' readonly' : '') + '>' + esc(n.body) + '</textarea></div><div class="pv" id="pvbox"><div id="pv" class="wait">Loading preview...</div></div></div>' +
      '<div class="foot"><span id="wc"></span><span class="sp"></span><span>Edited ' + ago(n.updated) + '</span></div>';
    count(); renderPreview();
    if (focus && !tr) { const t = $('#body'); t.focus(); }
  }
  const count = () => { const n = note(S.ui.sel), w = $('#wc'); if (n && w) w.textContent = words(n.body) + ' words, ' + n.body.length + ' characters'; };
  function renderAll() { renderNav(); renderList(); renderEditor(); }

  // ---------- actions ----------
  const TEMPLATES = {
    blank: ['', ''],
    daily: ['Daily note', '# Daily note\n\n## Plan\n\n* \n\n## Notes\n\n\n## Done\n\n* \n'],
    meeting: ['Meeting notes', '# Meeting\n\n#C#Date## \n#B#People## \n\n## Agenda\n\n* \n\n## Decisions\n\n* \n\n## Actions\n\n* %game.amber(todo) \n'],
    todo: ['To-do list', '# To-do\n\n* %game.green(now) \n* %game.amber(next) \n* %game.cyan(later) \n'],
    idea: ['Idea', '# Idea\n\n#Y.lacquer(the spark)\n\n## Why it matters\n\n\n## First step\n\n'],
  };
  function newNote(tpl) {
    const t = TEMPLATES[tpl || 'blank'], now = Date.now(), v = S.ui.view;
    const nbId = v.startsWith('nb:') ? v.slice(3) : (S.notebooks[0] && S.notebooks[0].id);
    const n = { id: uid(), title: '', body: t[1], nb: nbId, tags: S.ui.tag ? [S.ui.tag] : [], pinned: false, created: now, updated: now, trashed: 0 };
    if (!S.notebooks.length) { const b = { id: uid(), name: 'My notes', color: COLORS[0] }; S.notebooks.push(b); n.nb = b.id; }
    S.notes.unshift(n); S.ui.sel = n.id; if (v === 'trash') S.ui.view = 'all'; S.ui.q = '';
    save(); renderAll(); pane('ed'); const ti = $('#title'); if (ti) ti.focus();
  }
  function touch(n) { n.updated = Date.now(); save(); }
  function openNote(id) { S.ui.sel = id; save(); renderList(); renderEditor(); pane('ed'); }
  function trashNote(n) { n.trashed = Date.now(); n.pinned = false; touch(n); const r = visible(); S.ui.sel = r[0] ? r[0].id : ''; renderAll(); pane('list'); toast('Moved to Trash'); }
  function download(name, text, type) { const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([text], { type: type || 'text/plain' })); a.download = name; document.body.append(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 500); }
  const fname = (n) => (titleOf(n).replace(/[^\w\- ]+/g, '').trim().replace(/\s+/g, '-') || 'note');
  function importFiles(files) {
    [...files].forEach((f) => {
      const rd = new FileReader();
      rd.onload = () => {
        const text = String(rd.result);
        if (/\.json$/i.test(f.name)) {
          try {
            const d = JSON.parse(text); if (!d || !Array.isArray(d.notes)) throw new Error('x');
            const ids = new Set(S.notebooks.map((b) => b.id)); (d.notebooks || []).forEach((b) => { if (!ids.has(b.id)) S.notebooks.push({ id: String(b.id), name: String(b.name || 'Notebook'), color: String(b.color || COLORS[0]) }); });
            const have = new Set(S.notes.map((n) => n.id)); let c = 0;
            d.notes.forEach((n) => { if (!have.has(n.id)) { S.notes.push({ id: String(n.id), title: String(n.title || ''), body: String(n.body || ''), nb: String(n.nb || (S.notebooks[0] && S.notebooks[0].id)), tags: (n.tags || []).map(String), pinned: !!n.pinned, created: +n.created || Date.now(), updated: +n.updated || Date.now(), trashed: +n.trashed || 0 }); c++; } });
            save(); renderAll(); toast('Imported ' + c + ' notes');
          } catch (e) { toast('That backup could not be read'); }
        } else {
          const now = Date.now(), v = S.ui.view;
          const n = { id: uid(), title: f.name.replace(/\.[^.]+$/, ''), body: text.replace(/^---\n[\s\S]*?\n---\n/, ''), nb: v.startsWith('nb:') ? v.slice(3) : S.notebooks[0].id, tags: [], pinned: false, created: now, updated: now, trashed: 0 };
          S.notes.unshift(n); S.ui.sel = n.id; save(); renderAll(); toast('Imported ' + f.name);
        }
      };
      rd.readAsText(f);
    });
  }
  function pickFiles() { const i = document.createElement('input'); i.type = 'file'; i.multiple = true; i.accept = '.kd,.kn,.md,.txt,.json,text/plain'; i.onchange = () => importFiles(i.files); i.click(); }

  // ---------- Keydown insert helpers ----------
  const HL = [['R', 'Red', '#f25555'], ['O', 'Orange', '#ff9b3d'], ['GL', 'Gold', '#e3a600'], ['Y', 'Yellow', '#f0d400'], ['L', 'Lime', '#8ad21a'], ['G', 'Green', '#22b573'], ['TU', 'Turquoise', '#1fd0b4'], ['T', 'Teal', '#0e9aa7'], ['C', 'Cyan', '#17c8e8'], ['B', 'Blue', '#3b82f6'], ['PR', 'Purple', '#a35cf2'], ['PK', 'Pink', '#ec5fa5'], ['SL', 'Slate', '#8497ad']];
  const CORE8 = ['red', 'orange', 'amber', 'green', 'cyan', 'blue', 'purple', 'pink'], EXTRA = ['gold', 'lime', 'turquoise', 'teal', 'quartz', 'foggy', 'slate'];
  const FAMS = [
    ['Gel Bubble', (c) => '#' + c + '#', 'HL'], ['Milky Gel', (c) => '%milk.' + c + '(', 'R CR CO O GL Y V L M G TU C S B IN PR MG PK W SL'], ['Aero Prism', (c) => '%prism.' + c + '(', Array.from({ length: 20 }, (_, i) => String(i + 1)).join(' ')],
    ['Aero Jelly', (c) => '%jelly.' + c + '(', 'R CR CO O AM Y V LM M EM T AQ S B IN PU MG P SL IC'], ['Gel Game', (c) => '%game.' + c + '(', CORE8.join(' ')], ['Gel Cling', (c) => '%cling.' + c + '(', CORE8.join(' ')], ['Liquid Pool', (c) => '%floor.' + c + '(', CORE8.join(' ')],
    ['Glass Lens', (c) => '%edge.' + c + '(', CORE8.join(' ')], ['Gel Bingo', (c) => '%bingo.' + c + '(', CORE8.concat(EXTRA, 'void').join(' ')], ['Sea-Glass', (c) => '%sea.' + c + '(', CORE8.concat(EXTRA, 'rose').filter((x) => x !== 'slate' || true).join(' ')],
  ];
  const PENS = [['Highlight', (c) => '#' + c + '#', '##'], ['Underline', (c) => '#' + c + '#', '#_'], ['Strike', (c) => '#' + c + '#', '#~'], ['Box', (c) => '#' + c + '#', '#='], ['Lacquer', (c) => '#' + c + '.lacquer(', ')'], ['Papercut', (c) => '#' + c + '.papercut(', ')'], ['Marker', (c) => '#' + c + '.marker(', ')'], ['Glow', (c) => '#' + c + '.glow(', ')']];
  function wrap(t, a, b, ph) {
    const s = t.selectionStart, e = t.selectionEnd, v = t.value, sel = v.slice(s, e) || ph || 'text';
    t.focus(); t.setRangeText(a + sel + b, s, e, 'end');
    t.setSelectionRange(s + a.length, s + a.length + sel.length); t.dispatchEvent(new Event('input', { bubbles: true }));
  }
  function linePre(t, p) {
    const v = t.value, s = t.selectionStart, ls = v.lastIndexOf('\n', s - 1) + 1; t.focus(); t.setRangeText(p, ls, ls, 'end'); t.setSelectionRange(s + p.length, s + p.length); t.dispatchEvent(new Event('input', { bubbles: true }));
  }
  function stylePicker(btn) {
    const t = $('#body'); if (!t) return;
    let fam = 0, pen = 0;
    const draw = (el) => {
      const f = FAMS[fam], codes = f[2] === 'HL' ? HL.map((h) => h[0]) : f[2].split(' ');
      el.innerHTML = '<div class="lab">Highlights and pens</div><div class="fam">' + PENS.map((p, i) => '<button data-a="pen" data-i="' + i + '" class="' + (i === pen ? 'on' : '') + '">' + p[0] + '</button>').join('') + '</div><div class="sw">' + HL.map((h) => '<button data-a="hl" data-c="' + h[0] + '" style="background:' + h[2] + '" title="' + h[1] + '" aria-label="' + h[1] + '"></button>').join('') + '</div><hr>' +
        '<div class="lab">Chips</div><div class="fam">' + FAMS.map((x, i) => '<button data-a="fam" data-i="' + i + '" class="' + (i === fam ? 'on' : '') + '">' + x[0] + '</button>').join('') + '</div><div class="codes">' + codes.map((c) => '<button data-a="chip" data-c="' + c + '">' + c + '</button>').join('') + '</div>';
    };
    const el = pop(btn, '', (a, b, root) => {
      if (a === 'pen') { pen = +b.dataset.i; draw(root); }
      else if (a === 'fam') { fam = +b.dataset.i; draw(root); }
      else if (a === 'hl') { const p = PENS[pen], o = p[1](b.dataset.c); wrap(t, o, p[2], 'text'); closeAll(); }
      else if (a === 'chip') { const f = FAMS[fam], o = f[1](b.dataset.c); wrap(t, o, f[2] === 'HL' ? '#' : ')', 'text'); closeAll(); }
    }, 360);
    draw(el);
  }

  // ---------- events ----------
  document.addEventListener('click', (e) => {
    const t = e.target;
    const v = t.closest('[data-v]'); if (v) { S.ui.view = v.dataset.v; S.ui.tag = ''; save(); renderNav(); renderList(); pane('list'); return; }
    const tg = t.closest('[data-t]'); if (tg) { S.ui.tag = S.ui.tag === tg.dataset.t ? '' : tg.dataset.t; save(); renderNav(); renderList(); pane('list'); return; }
    const c = t.closest('[data-n]'); if (c) { openNote(c.dataset.n); return; }
    const m = t.closest('[data-m]'); if (m) { S.ui.mode = m.dataset.m; save(); renderEditor(); return; }
    const rt = t.closest('[data-rt]'); if (rt) { const n = note(S.ui.sel); n.tags = n.tags.filter((x) => x !== rt.dataset.rt); touch(n); renderEditor(); renderNav(); renderList(); return; }
    const f = t.closest('[data-f]'); if (f) { const ta = $('#body'); if (!ta) return; const k = f.dataset.f; if (k === 'style') { stylePicker(f); return; } if (k === 'b') wrap(ta, '**', '**', 'bold'); else if (k === 'i') wrap(ta, '*', '*', 'italic'); else if (k === 'code') wrap(ta, '`', '`', 'code'); else if (k === 'h1') linePre(ta, '## '); else if (k === 'ul') linePre(ta, '* '); else if (k === 'quote') linePre(ta, '> '); else if (k === 'sub') linePre(ta, '-# '); return; }
    const a = t.closest('[data-a]'); if (!a || a.closest('.pop')) return;
    const act = a.dataset.a, n = note(S.ui.sel);
    if (act === 'new') pop(a, '<div class="lab">New note</div>' + Object.entries({ blank: 'Blank note', daily: 'Daily note', meeting: 'Meeting notes', todo: 'To-do list', idea: 'Idea' }).map(([k, l]) => '<button class="mi" data-a="tpl" data-k="' + k + '">' + ico('note', 16) + l + '</button>').join(''), (x, b) => { if (x === 'tpl') { closeAll(); newNote(b.dataset.k); } }, 220);
    else if (act === 'newnb') ask('New notebook', 'Name', '', (name) => { const b = { id: uid(), name, color: COLORS[S.notebooks.length % COLORS.length] }; S.notebooks.push(b); S.ui.view = 'nb:' + b.id; save(); renderAll(); });
    else if (act === 'nbmenu') { const b = nbOf(S.ui.view.slice(3)); if (b) pop(a, '<button class="mi" data-a="ren">' + ico('edit', 16) + 'Rename</button><div class="lab">Color</div><div class="sw">' + COLORS.map((c) => '<button data-a="col" data-c="' + c + '" style="background:' + c + '" class="' + (c === b.color ? 'on' : '') + '" aria-label="Color"></button>').join('') + '</div><hr><button class="mi danger" data-a="delnb">' + ico('trash', 16) + 'Delete notebook</button>', (x, el) => { closeAll(); if (x === 'ren') ask('Rename notebook', 'Name', b.name, (v2) => { b.name = v2; save(); renderAll(); }); else if (x === 'col') { b.color = el.dataset.c; save(); renderAll(); } else if (x === 'delnb') { if (S.notebooks.length < 2) return toast('Keep at least one notebook'); confirmBox('Delete "' + b.name + '"?', 'Its notes move to the next notebook.', 'Delete', () => { const to = S.notebooks.find((y) => y.id !== b.id); S.notes.forEach((q) => { if (q.nb === b.id) q.nb = to.id; }); S.notebooks = S.notebooks.filter((y) => y.id !== b.id); S.ui.view = 'all'; save(); renderAll(); }); } }, 230); }
    else if (act === 'theme') pop(a, [['poolside', 'Poolside Dark'], ['dark', 'Classic dark'], ['light', 'Light']].map(([k, l]) => '<button class="mi" data-a="th" data-k="' + k + '">' + (theme() === k ? ico('check', 16) : '<span style="width:16px"></span>') + l + '</button>').join(''), (x, b) => { setTheme(b.dataset.k); closeAll(); }, 200);
    else if (act === 'backup') { download('humidnotes-backup.json', JSON.stringify({ app: 'humidnotes', v: 1, notebooks: S.notebooks, notes: S.notes }, null, 1), 'application/json'); toast('Backup saved'); }
    else if (act === 'import') pickFiles();
    else if (act === 'tonav') pane('nav'); else if (act === 'tolist') pane('list');
    else if (act === 'empty') confirmBox('Empty the Trash?', 'These notes will be gone for good.', 'Empty', () => { S.notes = S.notes.filter((q) => !q.trashed); S.ui.sel = ''; save(); renderAll(); });
    else if (n && act === 'pin') { n.pinned = !n.pinned; touch(n); renderAll(); }
    else if (n && act === 'restore') { n.trashed = 0; touch(n); S.ui.view = 'all'; renderAll(); toast('Restored'); }
    else if (n && act === 'purge') confirmBox('Delete forever?', 'This note cannot come back.', 'Delete', () => { S.notes = S.notes.filter((q) => q !== n); S.ui.sel = ''; save(); renderAll(); pane('list'); });
    else if (n && act === 'more') pop(a, '<button class="mi" data-a="dup">' + ico('copy', 16) + 'Duplicate</button><button class="mi" data-a="exp">' + ico('down', 16) + 'Export as .kd</button><button class="mi" data-a="cp">' + ico('copy', 16) + 'Copy Keydown text</button><button class="mi" data-a="prt">' + ico('print', 16) + 'Print</button><hr><button class="mi danger" data-a="del">' + ico('trash', 16) + 'Move to Trash</button>', (x) => {
      closeAll();
      if (x === 'dup') { const c = Object.assign({}, n, { id: uid(), title: (n.title || titleOf(n)) + ' copy', tags: n.tags.slice(), created: Date.now(), updated: Date.now(), pinned: false }); S.notes.unshift(c); S.ui.sel = c.id; save(); renderAll(); }
      else if (x === 'exp') download(fname(n) + '.kd', n.body);
      else if (x === 'cp') { try { navigator.clipboard.writeText(n.body); toast('Copied'); } catch (er) { toast('Copy failed'); } }
      else if (x === 'prt') { if (S.ui.mode === 'edit') { S.ui.mode = 'split'; renderEditor(); } setTimeout(() => print(), 450); }
      else if (x === 'del') trashNote(n);
    }, 230);
  });
  document.addEventListener('input', (e) => {
    const t = e.target, n = note(S.ui.sel);
    if (t.id === 'q') { S.ui.q = t.value; save(); const cur = t.selectionStart; renderList(); const q = $('#q'); q.focus(); q.setSelectionRange(cur, cur); }
    else if (n && t.id === 'body') { n.body = t.value; touch(n); count(); scheduleView(); clearTimeout(input.t); input.t = setTimeout(() => { renderList(); }, 500); }
    else if (n && t.id === 'title') { n.title = t.value; touch(n); clearTimeout(input.t); input.t = setTimeout(renderList, 400); }
  });
  const input = {};
  document.addEventListener('change', (e) => {
    const t = e.target, n = note(S.ui.sel);
    if (t.id === 'sort') { S.ui.sort = t.value; save(); renderList(); }
    else if (n && t.id === 'nbsel') { n.nb = t.value; touch(n); renderNav(); renderList(); }
  });
  document.addEventListener('keydown', (e) => {
    const mod = e.metaKey || e.ctrlKey, n = note(S.ui.sel);
    if (e.target.id === 'tagin' && (e.key === 'Enter' || e.key === ',') && n) { e.preventDefault(); const v = e.target.value.trim().toLowerCase().replace(/[^\w\- ]/g, '').replace(/\s+/g, '-'); if (v && !n.tags.includes(v)) { n.tags.push(v); touch(n); renderEditor(); renderNav(); renderList(); const ti = $('#tagin'); if (ti) ti.focus(); } else e.target.value = ''; return; }
    if (e.key === 'Escape') { closeAll(); return; }
    if (!mod) return;
    const k = e.key.toLowerCase();
    if (k === 'n') { e.preventDefault(); newNote(); }
    else if (k === 'k') { e.preventDefault(); pane('list'); const q = $('#q'); if (q) q.focus(); }
    else if (k === '/') { e.preventDefault(); S.ui.mode = S.ui.mode === 'split' ? 'view' : S.ui.mode === 'view' ? 'edit' : 'split'; save(); renderEditor(true); }
    else if ((k === 'b' || k === 'i') && e.target.id === 'body') { e.preventDefault(); if (k === 'b') wrap(e.target, '**', '**', 'bold'); else wrap(e.target, '*', '*', 'italic'); }
  });
  addEventListener('dragover', (e) => { if (e.dataTransfer && [...e.dataTransfer.types].includes('Files')) e.preventDefault(); });
  addEventListener('drop', (e) => { if (e.dataTransfer && e.dataTransfer.files.length) { e.preventDefault(); importFiles(e.dataTransfer.files); } });
  addEventListener('beforeunload', () => { try { localStorage.setItem(KEY, JSON.stringify(S)); } catch (e) { /* ok */ } });
  try { matchMedia('(prefers-color-scheme: dark)').addEventListener('change', scheduleView); } catch (e) { /* ok */ }

  if (!S.ui.sel || !note(S.ui.sel)) { const r = visible(); S.ui.sel = r[0] ? r[0].id : ''; }
  renderAll();
  window.Humidnotes = { state: () => S, newNote };
})();
