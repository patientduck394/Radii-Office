// Humidnotes: notebooks, notes and a live Keydown editor. Everything is kept in this browser (localStorage), nothing is sent anywhere.
(() => {
  'use strict';
  const $ = (s, r = document) => r.querySelector(s);
  const KEY = 'hn-data';
  const SHELF = ['#22d3c5', '#ff9b3d', '#7bd957', '#ff6b8b', '#a98bff', '#ffd23d', '#5aa9ff', '#9aa7b4'];
  const uid = () => Date.now().toString(36) + Math.random().toString(36).slice(2, 7);
  const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

  // ---------- Vadivam icons ----------
  const NAMES = { note: 'sticky-note', book: 'notebook', pin: 'pin', trash: 'trash', search: 'search', plus: 'plus', theme: 'palette', down: 'download', up: 'upload', eye: 'eye', edit: 'pencil', visual: 'wand', split: 'split', back: 'arrow-left', more: 'ellipsis', style: 'sparkles', copy: 'copy', print: 'printer', x: 'x', check: 'check', restore: 'undo', menu: 'menu', list: 'list', quote: 'quote', code: 'code', head: 'type', italic: 'italic', vol: 'volume-2', voloff: 'volume', max: 'maximize', min: 'minimize', outline: 'list-checks', bot: 'bot', folder: 'folder', file: 'sticky-note', tag: 'tag', gear: 'settings', hash: 'hash', chev: 'arrow-down', pen: 'pen', marker: 'highlighter', eraser: 'eraser', undo: 'undo', redo: 'redo', clock: 'clock', cloud: 'cloud', users: 'users', user: 'user', share: 'share', phone: 'smartphone', lock: 'lock', key: 'key', layers: 'layers', hand: 'hand', sync: 'refresh-cw', link: 'link', image: 'image' };
  const ico = (n, s = 18) => {
    const set = window.PHV_ALL || {}, inner = set[NAMES[n]] || '';
    return '<svg width="' + s + '" height="' + s + '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + inner + '</svg>';
  };
  const paintIcons = (root = document) => root.querySelectorAll('[data-i]').forEach((e) => { e.innerHTML = ico(e.dataset.i, +e.dataset.s || 18); });


  // ---------- sounds (made with the Web Audio synthesizer, nothing is downloaded) ----------
  let actx = null, soundOn = true;
  try { soundOn = localStorage.getItem('hn-sound') !== 'off'; } catch (e) { /* on */ }
  function tone(f, d, type, vol, at, slide) {
    if (!soundOn) return;
    try {
      actx = actx || new (window.AudioContext || window.webkitAudioContext)();
      if (actx.state === 'suspended') actx.resume();
      const t0 = actx.currentTime + (at || 0), o = actx.createOscillator(), g = actx.createGain();
      o.type = type || 'sine'; o.frequency.setValueAtTime(f, t0); if (slide) o.frequency.exponentialRampToValueAtTime(slide, t0 + d);
      g.gain.setValueAtTime(0.0001, t0); g.gain.exponentialRampToValueAtTime(vol || 0.05, t0 + 0.012); g.gain.exponentialRampToValueAtTime(0.0001, t0 + d);
      o.connect(g); g.connect(actx.destination); o.start(t0); o.stop(t0 + d + 0.03);
    } catch (e) { /* no audio */ }
  }
  const SFX = {
    tap: () => tone(1180, 0.05, 'triangle', 0.035),
    pick: () => { tone(660, 0.07, 'sine', 0.05); tone(990, 0.09, 'sine', 0.04, 0.05); },
    fresh: () => [523, 659, 784, 1047].forEach((f, i) => tone(f, 0.16, 'triangle', 0.05, i * 0.06)),
    pin: () => { tone(880, 0.1, 'sine', 0.06); tone(1320, 0.18, 'sine', 0.05, 0.08); },
    trash: () => tone(520, 0.22, 'sawtooth', 0.035, 0, 140),
    restore: () => tone(300, 0.2, 'triangle', 0.05, 0, 760),
    theme: () => [392, 494, 587].forEach((f, i) => tone(f, 0.14, 'sine', 0.05, i * 0.05)),
    done: () => { tone(784, 0.1, 'triangle', 0.05); tone(1175, 0.2, 'triangle', 0.05, 0.09); },
  };
  const sfx = (n) => { if (SFX[n]) SFX[n](); };

  // ---------- Keydown syntax colors for the writing box ----------
  const HLC = { R: '#f25555', O: '#ff9b3d', GL: '#e3a600', Y: '#f0d400', L: '#8ad21a', G: '#22b573', TU: '#1fd0b4', T: '#0e9aa7', C: '#17c8e8', B: '#3b82f6', PR: '#a35cf2', PK: '#ec5fa5', SL: '#8497ad' };
  const TOKEN = /(\{import [^}\n]*\})|(\\.)|(`[^`\n]+`)|(%[a-z]+\.[A-Za-z0-9]+\()([^)\n]*)(\))|(#[A-Z]{1,2}\.[a-z]+\()([^)\n]*)(\))|(#[A-Z]{1,2}#)([^#\n]*)(#[#_~=\]\-]?)|(\*\*[^*\n]+\*\*)|((?:^|[^*])\*[^*\n]+\*(?!\*))|(&amp;&amp;[^&\n]+&amp;&amp;)/g;
  function inline(t) {
    return t.replace(TOKEN, (all, imp, esc1, code, chipO, chipT, chipC, penO, penT, penC, tagO, tagT, tagC, bold, ital, spark) => {
      if (imp) return '<span class="s-mod">' + imp + '</span>';
      if (esc1) return '<span class="s-x">' + esc1 + '</span>';
      if (code) return '<span class="s-c">' + code + '</span>';
      if (chipO) return '<span class="s-chip">' + chipO + '</span><span class="s-in">' + chipT + '</span><span class="s-chip">' + chipC + '</span>';
      if (penO) return '<span class="s-pen">' + penO + '</span><span class="s-in">' + penT + '</span><span class="s-pen">' + penC + '</span>';
      if (tagO) { const col = HLC[tagO.slice(1, -1)] || 'var(--hi)'; return '<span class="s-tag" style="--k:' + col + '">' + tagO + '</span><span class="s-in">' + tagT + '</span><span class="s-tag" style="--k:' + col + '">' + tagC + '</span>'; }
      if (bold) return '<span class="s-bold">' + bold + '</span>';
      if (ital) { const i = ital.indexOf('*'); return ital.slice(0, i) + '<span class="s-it">' + ital.slice(i) + '</span>'; }
      if (spark) return '<span class="s-spark">' + spark + '</span>';
      return all;
    });
  }
  function hlText(src) {
    const e = src.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
    return e.split('\n').map((line) => {
      let m;
      if ((m = /^(#{1,6}=?)( .*)$/.exec(line))) return '<span class="s-h">' + m[1] + m[2] + '</span>';
      if ((m = /^(-# )(.*)$/.exec(line))) return '<span class="s-sub">' + m[1] + inline(m[2]) + '</span>';
      if ((m = /^(&gt; ?)(.*)$/.exec(line))) return '<span class="s-q">' + m[1] + '</span>' + inline(m[2]);
      if ((m = /^(\s*[*+-] )(.*)$/.exec(line))) return '<span class="s-b">' + m[1] + '</span>' + inline(m[2]);
      return inline(line);
    }).join('\n');
  }
  function paintHl() { const t = $('#body'), h = $('#hl'); if (!t || !h) return; h.innerHTML = hlText(t.value) + '\n'; h.scrollTop = t.scrollTop; }

  // ---------- storage ----------
  const WELCOME = `# Welcome to Humidnotes!

Every note here is written in **Keydown**, so a few typed tags turn into formatting. The left side shows how this note is written!

## Try these

* **bold**, *italic* and \`code\`
* #C#a cyan highlight## and #Y#a yellow gel underline#_
* #R.lacquer(a glossy lacquer lens) and #O.papercut(cut paper)
* chips: %prism.12(Ocean) %jelly.AQ(Aqua) %milk.G(Emerald) %game.amber(Gold) %sea.pink(Blossom)

> The **Style** button above the page inserts highlights and chips for you!

-# Notes save by themselves in this browser. Use Backup on the shelf to keep a copy!
`;
  const DEF = { view: 'all', tag: '', q: '', sel: '', mode: 'split', sort: 'updated', left: true, right: true, lt: 'files', rt: 'outline', tabs: [], fold: {} };
  function fresh() {
    const nb = { id: uid(), name: 'My notes', color: SHELF[0] }, now = Date.now();
    return { v: 2, notebooks: [nb], notes: [{ id: uid(), title: 'Welcome to Humidnotes', body: WELCOME, nb: nb.id, tags: ['welcome'], pinned: true, created: now, updated: now, trashed: 0 }], ui: Object.assign({}, DEF) };
  }
  function load() {
    try { const t = localStorage.getItem(KEY); if (t) { const d = JSON.parse(t); if (d && Array.isArray(d.notes) && Array.isArray(d.notebooks)) { d.ui = Object.assign({}, DEF, d.ui); d.notebooks.forEach((b) => { if (!/^#[0-9a-f]{6}$/i.test(b.color)) b.color = SHELF[0]; }); return d; } } } catch (e) { /* start fresh */ }
    return fresh();
  }
  const S = load();
  let saveT = 0;
  function save() { clearTimeout(saveT); saveT = setTimeout(flush, 250); }
  function flush() { try { localStorage.setItem(KEY, JSON.stringify(S)); const sv = $('#saved'); if (sv) { sv.textContent = 'Saved'; sv.classList.remove('pulse'); void sv.offsetWidth; sv.classList.add('pulse'); } } catch (e) { toast('This browser is full or blocks storage. Make a backup!'); } }

  // ---------- helpers ----------
  const note = (id) => S.notes.find((n) => n.id === id);
  const nbOf = (id) => S.notebooks.find((b) => b.id === id);
  const titleOf = (n) => n.title.trim() || (n.body.split('\n').map((l) => l.replace(/^[#>*\-\s]+/, '').trim()).find(Boolean) || 'Untitled').slice(0, 60);
  const plain = (b) => b.replace(/%[a-z]+\.[A-Za-z0-9]+\(([^)]*)\)/g, '$1').replace(/#[A-Z]{1,2}\.[a-z]+\(([^)]*)\)/g, '$1').replace(/#[A-Z]{1,2}#([^#]*)#[#_~=\]\-]?/g, '$1').replace(/^[#>*\-\s]+/gm, '').replace(/[*`_]/g, '').replace(/\s+/g, ' ').trim();
  function ago(t) { const s = (Date.now() - t) / 1000; if (s < 60) return 'just now'; if (s < 3600) return Math.floor(s / 60) + ' min ago'; if (s < 86400) return Math.floor(s / 3600) + ' h ago'; const d = new Date(t); return d.toLocaleDateString(undefined, { month: 'short', day: 'numeric', year: d.getFullYear() === new Date().getFullYear() ? undefined : 'numeric' }); }
  function toast(m) { const t = document.createElement('div'); t.className = 'toast'; t.textContent = m; document.body.append(t); setTimeout(() => t.remove(), 2600); }
  function visible() {
    const q = S.ui.q.trim().toLowerCase(), v = S.ui.view;
    let r = S.notes.filter((n) => (v === 'trash' ? n.trashed : !n.trashed));
    if (v === 'pinned') r = r.filter((n) => n.pinned); else if (v.startsWith('nb:')) r = r.filter((n) => n.nb === v.slice(3));
    if (S.ui.tag) r = r.filter((n) => n.tags.includes(S.ui.tag));
    if (q) r = r.filter((n) => (n.title + '\n' + n.body + '\n' + n.tags.join(' ')).toLowerCase().includes(q));
    const k = S.ui.sort;
    r.sort((a, b) => (b.pinned - a.pinned) || (k === 'title' ? titleOf(a).localeCompare(titleOf(b)) : k === 'created' ? b.created - a.created : b.updated - a.updated));
    return r;
  }
  const allTags = () => { const m = {}; S.notes.filter((n) => !n.trashed).forEach((n) => n.tags.forEach((t) => { m[t] = (m[t] || 0) + 1; })); return Object.keys(m).sort((a, b) => m[b] - m[a]); };
  function dayLabel(n) {
    if (n.pinned) return 'Pinned';
    const d = new Date(n.updated), t = new Date(); t.setHours(0, 0, 0, 0);
    const days = Math.floor((t - new Date(d.getFullYear(), d.getMonth(), d.getDate())) / 864e5);
    return days <= 0 ? 'Today' : days === 1 ? 'Yesterday' : days < 7 ? 'This week' : days < 31 ? 'This month' : 'Earlier';
  }

  // ---------- popups ----------
  const layer = $('#layer');
  const closeAll = () => { layer.innerHTML = ''; };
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
  function dialog(html) {
    closeAll();
    const sh = document.createElement('div'); sh.className = 'shade'; sh.innerHTML = '<div class="dlg" role="dialog" aria-modal="true">' + html + '</div>'; layer.append(sh);
    sh.addEventListener('mousedown', (e) => { if (e.target === sh) closeAll(); });
    return sh;
  }
  function ask(title, value, ok) {
    const sh = dialog('<h3>' + esc(title) + '</h3><input type="text" id="mi" value="' + esc(value || '') + '" maxlength="80" aria-label="' + esc(title) + '"><div class="acts"><button class="btn" data-x>Cancel</button><button class="btn solid" data-ok>OK</button></div>');
    const i = $('#mi', sh); i.focus(); i.select();
    const go = () => { const v = i.value.trim(); if (v) { closeAll(); ok(v); } };
    sh.addEventListener('click', (e) => { if (e.target.closest('[data-x]')) closeAll(); if (e.target.closest('[data-ok]')) go(); });
    i.addEventListener('keydown', (e) => { if (e.key === 'Enter') go(); if (e.key === 'Escape') closeAll(); });
  }
  function sure(title, text, label, ok) {
    const sh = dialog('<h3>' + esc(title) + '</h3><p>' + esc(text) + '</p><div class="acts"><button class="btn" data-x>Cancel</button><button class="btn solid" data-ok>' + esc(label) + '</button></div>');
    sh.addEventListener('click', (e) => { if (e.target.closest('[data-x]')) closeAll(); if (e.target.closest('[data-ok]')) { closeAll(); ok(); } });
  }

  // ---------- drawing ----------
  const app = $('#app');
  const obs = () => document.documentElement.dataset.layout !== 'classic';
  const pane = (p) => { app.dataset.pane = (p === 'list' && obs()) ? 'nav' : p; };
  const drawShelf = () => { if (obs()) drawTree(); else drawShelfClassic(); };
  function drawShelfClassic() {
    const live = S.notes.filter((n) => !n.trashed), v = S.ui.view, tags = allTags();
    const ln = (id, icon, name, n) => '<button class="ln' + (v === id && !S.ui.tag ? ' on' : '') + '" data-v="' + id + '"><span class="ico">' + ico(icon) + '</span><span>' + name + '</span><span class="ct">' + n + '</span></button>';
    $('#shelf').innerHTML = ln('all', 'note', 'All notes', live.length) + ln('pinned', 'pin', 'Pinned', live.filter((n) => n.pinned).length) +
      '<div class="cap"><span>Notebooks</span><button class="ib" data-a="newnb" title="New notebook" aria-label="New notebook">' + ico('plus', 15) + '</button></div>' +
      S.notebooks.map((b) => '<button class="spine' + (v === 'nb:' + b.id && !S.ui.tag ? ' on' : '') + '" data-v="nb:' + b.id + '" style="--c:' + b.color + '"><i></i><span>' + esc(b.name) + '</span><b>' + live.filter((n) => n.nb === b.id).length + '</b></button>').join('') +
      (tags.length ? '<div class="cap"><span>Tags</span></div><div class="tags">' + tags.map((t) => '<button class="tg' + (S.ui.tag === t ? ' on' : '') + '" data-t="' + esc(t) + '">#' + esc(t) + '</button>').join('') + '</div>' : '') +
      '<div class="cap"></div>' + ln('trash', 'trash', 'Trash', S.notes.filter((n) => n.trashed).length) +
      '<div class="foot-btns"><button class="btn sm" data-a="backup"><span class="ico">' + ico('down', 15) + '</span>Backup</button><button class="btn sm" data-a="import"><span class="ico">' + ico('up', 15) + '</span>Import</button></div>';
  }
  const viewName = () => { const v = S.ui.view; if (S.ui.tag) return '#' + S.ui.tag; if (v === 'all') return 'All notes'; if (v === 'pinned') return 'Pinned'; if (v === 'trash') return 'Trash'; const b = nbOf(v.slice(3)); return b ? b.name : 'Notebook'; };
  function drawList() {
    const rows = visible(), v = S.ui.view;
    let html = '', last = '';
    rows.forEach((n) => {
      if (S.ui.sort === 'updated') { const d = dayLabel(n); if (d !== last) { html += '<div class="day">' + d + '</div>'; last = d; } }
      const b = nbOf(n.nb);
      html += '<button class="row' + (S.ui.sel === n.id ? ' on' : '') + '" data-n="' + n.id + '"><div class="t">' + (n.pinned ? '<span class="ico">' + ico('pin', 14) + '</span>' : '') + '<span>' + esc(titleOf(n)) + '</span></div><div class="p">' + esc(plain(n.body).slice(0, 200) || 'Empty note') + '</div><div class="m">' + (b ? '<span style="--c:' + b.color + '"><i></i>' + esc(b.name) + '</span>' : '') + '<span>' + ago(n.updated) + '</span></div></button>';
    });
    $('#list').innerHTML = '<div class="nhead"><button class="ib back" data-a="tonav" aria-label="Notebooks">' + ico('back') + '</button><h2>' + esc(viewName()) + '</h2><select id="sort" aria-label="Sort notes"><option value="updated">Recent</option><option value="created">Created</option><option value="title">Title</option></select>' +
      (v.startsWith('nb:') ? '<button class="ib" data-a="nbmenu" aria-label="Notebook options">' + ico('more') + '</button>' : '') + (v === 'trash' ? '<button class="btn sm warn" data-a="empty">Empty</button>' : '') + '</div>' +
      '<div class="rows">' + (html || '<div class="void"><b>' + (S.ui.q ? 'Nothing found' : v === 'trash' ? 'Trash is empty' : 'No notes yet') + '</b>' + (S.ui.q ? 'Try other words.' : v === 'trash' ? 'Deleted notes wait here.' : 'Press New note to start writing!') + '</div>') + '</div>';
    $('#sort').value = S.ui.sort;
  }
  let viewT = 0, viewTok = 0;
  const scheduleView = () => { clearTimeout(viewT); viewT = setTimeout(drawRead, 260); };
  async function drawRead() {
    const n = note(S.ui.sel), box = $('#read'); if (!n || !box) return;
    const tok = ++viewTok;
    try {
      const out = await window.HNKeydown.render(n.body);
      if (tok === viewTok) { box.replaceChildren(out); out.querySelectorAll('.kd-tick').forEach((t) => { t.tabIndex = 0; }); try { window.HNKeydown.fix(out); } catch (e) { /* colors stay */ } }
    } catch (e) { if (tok === viewTok) box.innerHTML = '<pre style="white-space:pre-wrap">' + esc(n.body) + '</pre>'; }
  }

  // ---------- visual editing: the formatted note is the editing surface (Keydown's own live editor), and what you do is written back as Keydown text ----------
  let visT = 0;
  async function drawVis(focus) {
    const n = note(S.ui.sel), box = $('#vis'); if (!n || !box) return;
    try {
      const K = await window.HNKeydown.engine(); if (!box.isConnected || note(S.ui.sel) !== n) return;
      if (n.trashed) { box.replaceChildren(await window.HNKeydown.render(n.body)); return; }
      K.editor(box, { value: n.body, delay: 300, spellcheck: false, onChange: (t) => {
        if (note(S.ui.sel) !== n || t === n.body) return;
        n.body = t; touch(n); count(); clearTimeout(visT); visT = setTimeout(() => { drawList(); if (obs()) drawRside(); }, 500);
      } });
      box.querySelectorAll('.kd-tick').forEach((t) => { t.tabIndex = 0; });
      try { window.HNKeydown.fix(box); } catch (e) { /* colors stay */ }
      if (focus) box.focus();
    } catch (e) { box.textContent = n.body; }
  }
  // the toolbar in visual mode works on the selection in the formatted note
  function visFormat(k) {
    const box = $('#vis'); if (!box) return; const sl = window.getSelection(); if (!(sl.rangeCount && box.contains(sl.anchorNode))) box.focus();
    const ex = (c, v) => document.execCommand(c, false, v);
    if (k === 'b') ex('bold'); else if (k === 'i') ex('italic');
    else if (k === 'h1') { const cur = (document.queryCommandValue('formatBlock') || '').toLowerCase(); ex('formatBlock', cur === 'h2' ? 'div' : 'h2'); }
    else if (k === 'ul') ex('insertUnorderedList');
    else if (k === 'quote') { const cur = (document.queryCommandValue('formatBlock') || '').toLowerCase(); ex('formatBlock', cur === 'blockquote' ? 'div' : 'blockquote'); }
    else if (k === 'code') { const sel = String(window.getSelection() || ''); if (sel) ex('insertHTML', '<code>' + esc(sel) + '</code>'); }
    box.dispatchEvent(new Event('input', { bubbles: true }));
  }
  const words = (t) => (t.trim() ? t.trim().split(/\s+/).length : 0);
  function drawPage(focus) {
    const n = note(S.ui.sel), ed = $('#ed');
    if (!n) { ed.innerHTML = (obs() ? tabsHtml() : '') + '<div class="blank"><div><img src="favicon.svg?v=2" alt=""><b>Pick a note</b>or press Ctrl+N to write a new one!</div></div>'; return; }
    const tr = n.trashed, m = S.ui.mode;
    const bt = (f, label, inner) => '<button data-f="' + f + '" title="' + label + '" aria-label="' + label + '">' + inner + '</button>';
    ed.innerHTML = (obs() ? tabsHtml() : '') + '<div class="phead"><button class="ib back" data-a="tolist" aria-label="Notes">' + ico('back') + '</button><input class="title" id="title" type="text" placeholder="Untitled" maxlength="120" value="' + esc(n.title) + '" aria-label="Title"' + (tr ? ' disabled' : '') + '>' +
      '<div class="seg" role="group" aria-label="View"><button data-m="edit" class="' + (m === 'edit' ? 'on' : '') + '" title="Write" aria-label="Write">' + ico('edit', 16) + '</button><button data-m="split" class="' + (m === 'split' ? 'on' : '') + '" title="Write and read" aria-label="Write and read">' + ico('split', 16) + '</button><button data-m="view" class="' + (m === 'view' ? 'on' : '') + '" title="Read" aria-label="Read">' + ico('eye', 16) + '</button><button data-m="visual" class="' + (m === 'visual' ? 'on' : '') + '" title="Visual: edit the formatted note directly" aria-label="Visual editing">' + ico('visual', 16) + '</button></div>' +
      '<button class="ib" data-a="focus" title="Focus mode" aria-label="Focus mode">' + ico(document.body.classList.contains('focus') ? 'min' : 'max') + '</button>' + (tr ? '<button class="btn sm solid" data-a="restore"><span class="ico">' + ico('restore', 15) + '</span>Restore</button><button class="btn sm warn" data-a="purge">Delete forever</button>' : '<button class="ib' + (n.pinned ? ' on' : '') + '" data-a="pin" title="Pin" aria-label="Pin">' + ico('pin') + '</button><button class="ib" data-a="more" aria-label="More">' + ico('more') + '</button>') + '</div>' +
      '<div class="info"><select id="nbsel" aria-label="Notebook"' + (tr ? ' disabled' : '') + '>' + S.notebooks.map((b) => '<option value="' + b.id + '"' + (b.id === n.nb ? ' selected' : '') + '>' + esc(b.name) + '</option>').join('') + '</select><div class="chips">' + n.tags.map((t) => '<span class="chip">' + esc(t) + (tr ? '' : '<button data-rt="' + esc(t) + '" aria-label="Remove tag">' + ico('x', 12) + '</button>') + '</span>').join('') + (tr ? '' : '<input class="addtag" id="tagin" type="text" placeholder="+ tag" maxlength="24" aria-label="Add tag">') + '</div></div>' +
      (tr ? '' : '<div class="bar" role="toolbar" aria-label="Formatting">' + bt('h1', 'Heading', ico('head', 16)) + bt('b', 'Bold (Ctrl+B)', '<b>B</b>') + bt('i', 'Italic (Ctrl+I)', ico('italic', 16)) + bt('code', 'Code', ico('code', 16)) + '<span class="gap"></span>' + bt('ul', 'Bullet list', ico('list', 16)) + bt('quote', 'Quote', ico('quote', 16)) + (m === 'visual' ? '' : bt('sub', 'Subtext', '-#') + '<span class="gap"></span><button data-f="style" data-keep title="Highlights and chips">' + ico('style', 16) + 'Style</button><button data-f="outline" data-keep title="Jump to a heading">' + ico('outline', 16) + 'Outline</button><button data-f="draw" data-keep title="Draw in this note">' + ico('pen', 16) + 'Draw</button>') + '</div>') +
      '<div class="panes" data-mode="' + m + '"><div class="src"><div class="wrap"><pre id="hl" aria-hidden="true"></pre><textarea id="body" spellcheck="false" placeholder="Write in Keydown..." aria-label="Note"' + (tr ? ' readonly' : '') + '>' + esc(n.body) + '</textarea></div></div><div class="read">' + (m === 'visual' ? '<div id="vis" class="kd-out" role="textbox" aria-multiline="true" aria-label="Note, visual editing"></div>' : '<div id="read" class="dim">Loading...</div>') + '</div></div>' +
      '<div class="status"><span id="wc"></span><span class="sp"></span><span id="saved"></span><span>Edited ' + ago(n.updated) + '</span></div>';
    count(); drawRside();
    if (m === 'visual') drawVis(focus); else { paintHl(); drawRead(); if (focus && !tr) $('#body').focus(); }
  }
  const count = () => { const n = note(S.ui.sel), w = $('#wc'); if (n && w) w.textContent = words(n.body) + ' words, ' + n.body.length + ' characters'; };
  const drawAll = () => { applyLayout(); drawShelf(); drawList(); drawPage(); drawRside(); };


  // ---------- the Obsidian layout: a ribbon, a file tree, tabs, a right sidebar and a status bar ----------
  let oq = '';
  const tagOpen = {};
  const byTitle = (a, b) => titleOf(a).localeCompare(titleOf(b), undefined, { sensitivity: 'base' });
  function applyLayout() {
    app.classList.toggle('noleft', !S.ui.left); app.classList.toggle('noright', !S.ui.right);
    document.querySelectorAll('[data-r=left]').forEach((b) => b.classList.toggle('on', S.ui.left)); document.querySelectorAll('[data-r=right]').forEach((b) => b.classList.toggle('on', S.ui.right));
    if (obs() && app.dataset.pane === 'list') app.dataset.pane = 'nav';
  }
  function drawRibbon() {
    const r = $('#ribbon'); if (!r) return;
    const b = (k, i, t) => '<button class="rb" data-r="' + k + '" title="' + t + '" aria-label="' + t + '">' + ico(i, 19) + '</button>';
    r.innerHTML = b('left', 'menu', 'Toggle the left sidebar') + b('new', 'plus', 'New note (Ctrl+N)') + b('find', 'search', 'Search (Ctrl+O)') + b('tags', 'tag', 'Tags') + '<span class="sp"></span>' + b('lib', 'bot', 'Ask Lib (Ctrl+Shift+L)') + b('acct', 'cloud', 'Account and sync') + '<button class="rb" data-r="snd" id="rsnd" aria-label="Sounds"></button>' + b('theme', 'gear', 'Appearance') + b('right', 'outline', 'Toggle the right sidebar');
    paintSnd();
  }
  function tabsHtml() {
    S.ui.tabs = S.ui.tabs.filter((id, i, a) => note(id) && a.indexOf(id) === i);
    if (S.ui.sel && note(S.ui.sel) && !S.ui.tabs.includes(S.ui.sel)) S.ui.tabs.push(S.ui.sel);
    return '<div class="tabs" role="tablist">' + S.ui.tabs.map((id) => { const n = note(id); return '<div class="tab' + (id === S.ui.sel ? ' on' : '') + '" role="tab" data-n="' + id + '" title="' + esc(titleOf(n)) + '"><span>' + esc(titleOf(n)) + '</span><button class="tx" data-a="closetab" data-id="' + id + '" aria-label="Close tab">' + ico('x', 13) + '</button></div>'; }).join('') + '<button class="tplus" data-a="onew" title="New note" aria-label="New note">' + ico('plus', 15) + '</button></div>';
  }
  function openNote(id, newTab) {
    const cur = S.ui.sel, tabs = S.ui.tabs;
    if (!tabs.includes(id)) { const i = tabs.indexOf(cur); if (i >= 0 && !newTab) tabs[i] = id; else tabs.push(id); }
    S.ui.sel = id; save(); drawTree(); drawPage(); pane('ed');
  }
  function closeTab(id) {
    const i = S.ui.tabs.indexOf(id); if (i < 0) return;
    S.ui.tabs.splice(i, 1);
    if (S.ui.sel === id) S.ui.sel = S.ui.tabs[Math.min(i, S.ui.tabs.length - 1)] || '';
    save(); drawTree(); drawPage();
  }
  function drawTree() {
    const sh = $('#shelf'); if (!sh) return;
    const lt = S.ui.lt, live = S.notes.filter((n) => !n.trashed);
    const ot = (k, i, l) => '<button class="ot' + (lt === k ? ' on' : '') + '" data-lt="' + k + '" title="' + l + '" aria-label="' + l + '">' + ico(i, 17) + '</button>';
    let body = '';
    if (lt === 'files') {
      const row = (n) => '<button class="tn' + (S.ui.sel === n.id ? ' on' : '') + '" data-n="' + n.id + '" title="' + esc(titleOf(n)) + '"><span class="tt">' + esc(titleOf(n)) + '</span>' + (n.pinned ? '<span class="pn">' + ico('pin', 12) + '</span>' : '') + '</button>';
      const folder = (id, name, list, color, menu) => { const closed = !!S.ui.fold[id]; return '<div class="fd' + (closed ? ' closed' : '') + '"><div class="fh' + (S.ui.view === 'nb:' + id ? ' cur' : '') + '" data-fd="' + id + '"><i class="ch"></i>' + (color ? '<i class="dot" style="background:' + color + '"></i>' : '') + '<span class="fn">' + esc(name) + '</span><span class="ct">' + list.length + '</span>' + (menu ? '<button class="fm" data-a="nbmenu" data-id="' + id + '" aria-label="Folder options">' + ico('more', 14) + '</button>' : '') + '</div>' + (closed ? '' : '<div class="fc">' + (list.length ? list.slice().sort(byTitle).map(row).join('') : '<div class="emp">Empty</div>') + '</div>') + '</div>'; };
      const pinned = live.filter((n) => n.pinned), trash = S.notes.filter((n) => n.trashed);
      body = '<div class="otool"><button data-a="onew" title="New note" aria-label="New note">' + ico('plus', 16) + '</button><button data-a="otpl" title="New note from a template" aria-label="New note from a template">' + ico('file', 16) + '</button><button data-a="newnb" title="New notebook" aria-label="New notebook">' + ico('folder', 16) + '</button><button data-a="foldall" title="Collapse or expand all" aria-label="Collapse or expand all">' + ico('list', 16) + '</button></div><div class="tree">' +
        (pinned.length ? folder('_pin', 'Pinned', pinned) : '') + S.notebooks.map((b) => folder(b.id, b.name, live.filter((n) => n.nb === b.id), b.color, true)).join('') + (trash.length ? folder('_trash', 'Trash', trash) : '') + '</div>';
    } else if (lt === 'search') {
      body = '<div class="sp"><input id="oq" type="search" placeholder="Search notes" aria-label="Search notes" value="' + esc(oq) + '" autocomplete="off"></div><div class="tree" id="oqr"></div>';
    } else {
      const tags = allTags();
      body = '<div class="tree">' + (tags.length ? tags.map((t) => { const list = live.filter((n) => n.tags.includes(t)); return '<div class="fd' + (tagOpen[t] ? '' : ' closed') + '"><div class="fh" data-tg2="' + esc(t) + '"><i class="ch"></i><span class="fn">#' + esc(t) + '</span><span class="ct">' + list.length + '</span></div>' + (tagOpen[t] ? '<div class="fc">' + list.sort(byTitle).map((n) => '<button class="tn' + (S.ui.sel === n.id ? ' on' : '') + '" data-n="' + n.id + '"><span class="tt">' + esc(titleOf(n)) + '</span></button>').join('') + '</div>' : '') + '</div>'; }).join('') : '<div class="emp pad">No tags yet. Add one in a note.</div>') + '</div>';
    }
    sh.innerHTML = '<div class="otabs">' + ot('files', 'folder', 'Files') + ot('search', 'search', 'Search') + ot('tags', 'tag', 'Tags') + '</div>' + body + '<div class="lfoot"><span class="vn">' + ico('book', 15) + 'Humidnotes</span><button data-a="backup" title="Backup" aria-label="Backup">' + ico('down', 15) + '</button><button data-a="import" title="Import" aria-label="Import">' + ico('up', 15) + '</button></div>';
    if (lt === 'search') drawSearch();
  }
  function drawSearch() {
    const box = $('#oqr'); if (!box) return;
    const q = oq.trim().toLowerCase();
    if (!q) { box.innerHTML = '<div class="emp pad">Type to search every note.</div>'; return; }
    const hits = S.notes.filter((n) => !n.trashed && (n.title + '\n' + n.body + '\n' + n.tags.join(' ')).toLowerCase().includes(q)).sort(byTitle).slice(0, 80);
    box.innerHTML = hits.length ? hits.map((n) => { const p = plain(n.body), i = p.toLowerCase().indexOf(q), sn = i < 0 ? p.slice(0, 80) : (i > 30 ? '…' : '') + p.slice(Math.max(0, i - 30), i + 60); return '<button class="tn hit' + (S.ui.sel === n.id ? ' on' : '') + '" data-n="' + n.id + '"><span class="tt">' + esc(titleOf(n)) + '</span><span class="sn">' + esc(sn) + '</span></button>'; }).join('') : '<div class="emp pad">Nothing found.</div>';
  }
  function drawRside() {
    const rs = $('#rside'); if (!rs || !obs()) return;
    const n = note(S.ui.sel), rt = S.ui.rt;
    const ot = (k, i, l) => '<button class="ot' + (rt === k ? ' on' : '') + '" data-rt2="' + k + '" title="' + l + '" aria-label="' + l + '">' + ico(i, 17) + '</button>';
    let body = '';
    if (!n) body = '<div class="emp pad">No note is open.</div>';
    else if (rt === 'outline') {
      const heads = []; let pos = 0;
      n.body.split('\n').forEach((l) => { const m = /^(#{1,6})=? (.+)$/.exec(l); if (m) heads.push({ lvl: m[1].length, text: m[2].replace(/#[A-Z]{1,2}#|[*`]/g, '').trim(), pos }); pos += l.length + 1; });
      body = '<div class="rh">Outline</div>' + (heads.length ? heads.map((h) => '<button class="ol" data-a="ogo" data-pos="' + h.pos + '" data-len="' + h.text.length + '" style="padding-left:' + (10 + (h.lvl - 1) * 14) + 'px">' + esc(h.text) + '</button>').join('') : '<div class="emp pad">No headings yet. Start a line with # to add one.</div>');
    } else {
      const b = nbOf(n.nb), kv = (k, v) => '<div class="kv"><span>' + k + '</span><b>' + v + '</b></div>';
      body = '<div class="rh">Note info</div>' + kv('Notebook', b ? esc(b.name) : '-') + kv('Words', words(n.body)) + kv('Characters', n.body.length) + kv('Lines', n.body.split('\n').length) + kv('Created', new Date(n.created).toLocaleDateString(undefined, { month: 'short', day: 'numeric', year: 'numeric' })) + kv('Edited', ago(n.updated)) + kv('Pinned', n.pinned ? 'Yes' : 'No') + '<div class="rh">Tags</div><div class="chips2">' + (n.tags.length ? n.tags.map((t) => '<span>#' + esc(t) + '</span>').join('') : '<span class="emp">None</span>') + '</div>';
    }
    rs.innerHTML = '<div class="otabs">' + ot('outline', 'outline', 'Outline') + ot('info', 'file', 'Note info') + '</div><div class="rbody">' + body + '</div>';
  }
  function obsClick(t, e) {
    if (!obs()) return false;
    const cl = t.closest('[data-a=closetab]'); if (cl) { closeTab(cl.dataset.id); return true; }
    const r = t.closest('[data-r]');
    if (r) {
      const k = r.dataset.r;
      if (k === 'left') { S.ui.left = !S.ui.left; save(); applyLayout(); } else if (k === 'right') { S.ui.right = !S.ui.right; save(); applyLayout(); drawRside(); }
      else if (k === 'new') newNote();
      else if (k === 'find') { S.ui.left = true; S.ui.lt = 'search'; save(); applyLayout(); pane('nav'); drawTree(); const i = $('#oq'); if (i) i.focus(); }
      else if (k === 'tags') { S.ui.left = true; S.ui.lt = 'tags'; save(); applyLayout(); pane('nav'); drawTree(); }
      else if (k === 'lib') openLib(); else if (k === 'snd') snd.click();
      else if (k === 'theme') themePop(r);
      return true;
    }
    const lt = t.closest('[data-lt]'); if (lt) { S.ui.lt = lt.dataset.lt; save(); drawTree(); const i = $('#oq'); if (i) i.focus(); return true; }
    const rt = t.closest('[data-rt2]'); if (rt) { S.ui.rt = rt.dataset.rt2; save(); drawRside(); return true; }
    const a = t.closest('[data-a]');
    if (a && !a.closest('.pop')) {
      const act = a.dataset.a;
      if (act === 'onew') { newNote(); return true; }
      if (act === 'otpl') { $('#newbtn').dispatchEvent(new CustomEvent('click', { detail: { anchor: a } })); return true; }
      if (act === 'foldall') { const open = S.notebooks.some((b) => !S.ui.fold[b.id]); S.notebooks.forEach((b) => { S.ui.fold[b.id] = open; }); save(); drawTree(); return true; }
      if (act === 'nbmenu' && a.dataset.id) S.ui.view = 'nb:' + a.dataset.id;
      if (act === 'ogo') { const ta = $('#body'); if (ta) { const p = +a.dataset.pos, len = +a.dataset.len; ta.focus(); ta.setSelectionRange(p, p + len + 2); const lh = parseFloat(getComputedStyle(ta).lineHeight) || 24; ta.scrollTop = Math.max(0, ta.value.slice(0, p).split('\n').length * lh - 80); paintHl(); } else toast('Switch to Write or Split to jump there'); return true; }
    }
    const fd = !a && t.closest('[data-fd]'); if (fd) { const id = fd.dataset.fd; S.ui.fold[id] = !S.ui.fold[id]; if (!id.startsWith('_')) S.ui.view = 'nb:' + id; save(); drawTree(); return true; }
    const tg = t.closest('[data-tg2]'); if (tg) { const k = tg.dataset.tg2; tagOpen[k] = !tagOpen[k]; drawTree(); return true; }
    const c = t.closest('[data-n]'); if (c) { openNote(c.dataset.n, e.metaKey || e.ctrlKey); return true; }
    return false;
  }
  function themePop(anchor) {
    const L = window.HNTheme, cur = L.accent(), lay = L.layout();
    const mark = (on) => '<span class="ico">' + (on ? ico('check', 16) : '<span style="width:16px;display:inline-block"></span>') + '</span>';
    const html = () => '<div class="cap">Layout</div><button class="mi" data-a="lay" data-k="obs">' + mark(L.layout() === 'obs') + 'Obsidian</button><button class="mi" data-a="lay" data-k="classic">' + mark(L.layout() === 'classic') + 'Classic</button>' +
      '<div class="cap">Accent color</div><div class="sw acc">' + L.accents.map((a) => '<button data-a="acc" data-c="' + a[0] + '" style="--c:' + a[2] + '" class="' + (L.accent() === a[0] ? 'on' : '') + '" title="' + a[1] + '" aria-label="' + a[1] + '"></button>').join('') + '</div>' +
      '<div class="accrow"><button class="mi" data-a="acc" data-c="theme">' + mark(L.accent() === 'theme') + 'Theme color</button><label class="mi cust" title="Pick any color">Custom <input type="color" id="accin" value="' + (L.accentColor(L.accent()) || '#8b6cef') + '"></label></div>' +
      '<div class="cap">Theme</div>' + L.list.map((x) => '<button class="mi" data-a="th" data-k="' + x.id + '">' + mark(document.documentElement.dataset.theme === x.id) + x.n + '</button>').join('');
    const el = pop(anchor, html(), (x, b, root) => {
      if (x === 'th') { L.set(b.dataset.k); closeAll(); scheduleView(); sfx('theme'); return; }
      if (x === 'lay') { L.setLayout(b.dataset.k); closeAll(); drawRibbon(); drawAll(); scheduleView(); sfx('theme'); return; }
      if (x === 'acc') { L.setAccent(b.dataset.c); root.innerHTML = html(); wire(root); scheduleView(); sfx('pick'); }
    }, 250);
    const wire = (root) => { const i = $('#accin', root); if (i) i.addEventListener('input', () => { L.setAccent(i.value); scheduleView(); }); };
    wire(el);
  }

  // ---------- actions ----------
  const TEMPLATES = {
    blank: '', daily: '# Daily note\n\n## Plan\n\n* \n\n## Notes\n\n\n## Done\n\n* \n',
    meeting: '# Meeting\n\n#C#Date## \n#B#People## \n\n## Agenda\n\n* \n\n## Decisions\n\n* \n\n## Actions\n\n* %game.amber(todo) \n',
    todo: '# To-do\n\n* %game.green(now) \n* %game.amber(next) \n* %game.cyan(later) \n',
    idea: '# Idea\n\n#Y.lacquer(the spark)\n\n## Why it matters\n\n\n## First step\n\n',
  };
  function newNote(tpl) {
    const now = Date.now(), v = S.ui.view;
    if (!S.notebooks.length) S.notebooks.push({ id: uid(), name: 'My notes', color: SHELF[0] });
    const n = { id: uid(), title: '', body: TEMPLATES[tpl || 'blank'] || '', nb: v.startsWith('nb:') ? v.slice(3) : S.notebooks[0].id, tags: S.ui.tag ? [S.ui.tag] : [], pinned: false, created: now, updated: now, trashed: 0 };
    S.notes.unshift(n); S.ui.sel = n.id; if (v === 'trash') S.ui.view = 'all'; S.ui.q = ''; $('#q').value = '';
    save(); drawAll(); pane('ed'); sfx('fresh'); const fr = $('.row.on'); if (fr) fr.classList.add('fresh'); const ti = $('#title'); if (ti) ti.focus();
  }
  const touch = (n) => { n.updated = Date.now(); save(); };
  // ticking a checkbox in the preview rewrites that task line ("- [ ]" and "- [x]") in the note, so it is saved and sticks
  function flipTask(tick) {
    const n = note(S.ui.sel), read = $('#read'); if (!n || n.trashed || !read) return;
    const idx = Array.from(read.querySelectorAll('.kd-tick')).indexOf(tick); if (idx < 0) return;
    const lines = n.body.split('\n'); let k = -1, fence = false, hit = -1;
    for (let i = 0; i < lines.length; i++) {
      if (/^\s*(```|~~~)/.test(lines[i])) { fence = !fence; continue; }
      if (fence || !/^\s*[*+\-.~=]\s+\[[ xX]\]\s+\S/.test(lines[i])) continue;
      if (++k === idx) { hit = i; break; }
    }
    if (hit < 0) return;
    const on = /\[[xX]\]/.test(lines[hit]);
    lines[hit] = lines[hit].replace(/\[[ xX]\]/, on ? '[ ]' : '[x]');
    n.body = lines.join('\n');
    const item = tick.parentElement; if (item) { item.classList.toggle('done', !on); tick.setAttribute('aria-checked', String(!on)); }
    const ta = $('#body'); if (ta) ta.value = n.body;
    touch(n); paintHl(); count();
  }
  document.addEventListener('click', (e) => { const t = e.target.closest && e.target.closest('#read .kd-tick'); if (t) { e.preventDefault(); flipTask(t); } });
  // the little widgets ([on], [+3], [?doing]): a click in the preview rewrites that widget in the note, so it is saved and sticks
  document.addEventListener('kdx-wid-change', (e) => {
    const el = e.target, read = $('#read'); if (!el || !read || !read.contains(el)) return;
    const n = note(S.ui.sel); if (!n || n.trashed) return;
    const idx = Array.from(read.querySelectorAll('.kdx-wid')).indexOf(el); if (idx < 0) return;
    const re = /\[(?:on|off)\](?!\()|\[\+-?\d+\](?!\()|\[\?(?:[^\[\]\n|]{0,24}|[^\[\]\n]{1,160}\|[^\[\]\n]{0,160})\](?!\()/gi;
    const lines = n.body.split('\n'); let k = -1, fence = false, done = false;
    for (let i = 0; i < lines.length && !done; i++) {
      if (/^\s*(```|~~~)/.test(lines[i])) { fence = !fence; continue; }
      if (fence) continue;
      lines[i] = lines[i].replace(re, (m) => { if (done) return m; if (++k === idx) { done = true; return e.detail.to; } return m; });
    }
    if (!done) return;
    n.body = lines.join('\n'); const ta = $('#body'); if (ta) ta.value = n.body; touch(n); paintHl(); count();
  });
  // in visual mode the box is part of the editable note: flip it and let the editor write the change back
  function flipVisTick(t) { const item = t.parentElement, on = !item.classList.contains('done'); item.classList.toggle('done', on); t.setAttribute('aria-checked', String(on)); const box = $('#vis'); if (box) box.dispatchEvent(new Event('input', { bubbles: true })); }
  document.addEventListener('click', (e) => { const t = e.target.closest && e.target.closest('#vis .kd-tick'); if (t) { e.preventDefault(); flipVisTick(t); } });
  document.addEventListener('keydown', (e) => { if ((e.key === ' ' || e.key === 'Enter') && e.target.classList && e.target.classList.contains('kd-tick') && e.target.closest('#read')) { e.preventDefault(); flipTask(e.target); } else if ((e.key === ' ' || e.key === 'Enter') && e.target.classList && e.target.classList.contains('kd-tick') && e.target.closest('#vis')) { e.preventDefault(); flipVisTick(e.target); } });

  function trashNote(n) { n.trashed = Date.now(); n.pinned = false; S.ui.tabs = S.ui.tabs.filter((id) => id !== n.id); touch(n); const r = visible(); S.ui.sel = r[0] ? r[0].id : ''; drawAll(); pane('list'); toast('Moved to Trash'); sfx('trash'); }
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
            const ids = new Set(S.notebooks.map((b) => b.id)); (d.notebooks || []).forEach((b) => { if (!ids.has(b.id)) S.notebooks.push({ id: String(b.id), name: String(b.name || 'Notebook'), color: /^#[0-9a-f]{6}$/i.test(b.color) ? b.color : SHELF[0] }); });
            const have = new Set(S.notes.map((n) => n.id)); let c = 0;
            d.notes.forEach((n) => { if (!have.has(n.id)) { S.notes.push({ id: String(n.id), title: String(n.title || ''), body: String(n.body || ''), nb: String(n.nb || S.notebooks[0].id), tags: (n.tags || []).map(String), pinned: !!n.pinned, created: +n.created || Date.now(), updated: +n.updated || Date.now(), trashed: +n.trashed || 0 }); c++; } });
            save(); drawAll(); toast('Imported ' + c + ' notes');
          } catch (e) { toast('That backup could not be read'); }
        } else {
          const now = Date.now(), v = S.ui.view;
          const n = { id: uid(), title: f.name.replace(/\.[^.]+$/, ''), body: text.replace(/^---\n[\s\S]*?\n---\n/, ''), nb: v.startsWith('nb:') ? v.slice(3) : S.notebooks[0].id, tags: [], pinned: false, created: now, updated: now, trashed: 0 };
          S.notes.unshift(n); S.ui.sel = n.id; save(); drawAll(); toast('Imported ' + f.name);
        }
      };
      rd.readAsText(f);
    });
  }
  function pickFiles() { const i = document.createElement('input'); i.type = 'file'; i.multiple = true; i.accept = '.kd,.kn,.md,.txt,.json,text/plain'; i.onchange = () => importFiles(i.files); i.click(); }

  // ---------- Keydown insert helpers ----------
  const HL = [['R', 'Red', '#f25555'], ['O', 'Orange', '#ff9b3d'], ['GL', 'Gold', '#e3a600'], ['Y', 'Yellow', '#f0d400'], ['L', 'Lime', '#8ad21a'], ['G', 'Green', '#22b573'], ['TU', 'Turquoise', '#1fd0b4'], ['T', 'Teal', '#0e9aa7'], ['C', 'Cyan', '#17c8e8'], ['B', 'Blue', '#3b82f6'], ['PR', 'Purple', '#a35cf2'], ['PK', 'Pink', '#ec5fa5'], ['SL', 'Slate', '#8497ad']];
  const C8 = 'red orange amber green cyan blue purple pink';
  const FAMS = [
    ['Gel Bubble', (c) => '#' + c + '#', 'HL'], ['Milky Gel', (c) => '%milk.' + c + '(', 'R CR CO O GL Y V L M G TU C S B IN PR MG PK W SL'], ['Aero Prism', (c) => '%prism.' + c + '(', Array.from({ length: 20 }, (_, i) => String(i + 1)).join(' ')],
    ['Aero Jelly', (c) => '%jelly.' + c + '(', 'R CR CO O AM Y V LM M EM T AQ S B IN PU MG P SL IC'], ['Gel Game', (c) => '%game.' + c + '(', C8], ['Gel Cling', (c) => '%cling.' + c + '(', C8], ['Liquid Pool', (c) => '%floor.' + c + '(', C8],
    ['Glass Lens', (c) => '%edge.' + c + '(', C8], ['Gel Bingo', (c) => '%bingo.' + c + '(', C8 + ' gold lime turquoise teal quartz foggy slate void'], ['Sea-Glass', (c) => '%sea.' + c + '(', C8 + ' gold lime turquoise teal quartz foggy slate rose'],
  ];
  // ---------- the pen tray: pen and highlighter tips in the Keydown styles, a color menu, and a live preview ----------
  const BINGO = { R: 'red', O: 'orange', GL: 'gold', Y: 'amber', L: 'lime', G: 'green', TU: 'turquoise', T: 'teal', C: 'cyan', B: 'blue', PR: 'purple', PK: 'pink', SL: 'slate' };
  // [name, nib shape, mark look, opening text from a color code, closing text]
  const PENS = [
    ['Highlight', 'chisel', 'wash', (c) => '#' + c + '#', '##'], ['Underline', 'fine', 'under', (c) => '#' + c + '#', '#_'], ['Strike', 'fine', 'strike', (c) => '#' + c + '#', '#~'], ['Box', 'felt', 'box', (c) => '#' + c + '#', '#='],
    ['Lacquer', 'chisel', 'lens', (c) => '#' + c + '.lacquer(', ')'], ['Papercut', 'felt', 'cut', (c) => '#' + c + '.papercut(', ')'], ['Marker', 'chisel', 'rough', (c) => '#' + c + '.marker(', ')'], ['Glow', 'brush', 'glow', (c) => '#' + c + '.glow(', ')'],
  ];
  const CHIPPENS = [
    ['Bubble chip', 'felt', 'bubble', (c) => '#' + c + '#', '#'], ['Rim chip', 'brush', 'rim', (c) => '!!#' + c + '#', '#'], ['Aero chip', 'chisel', 'aero', (c) => '++' + c + '+', '++'],
    ['Aqua chip', 'brush', 'aqua', (c) => '#@' + c + '@', '@'], ['Bingo chip', 'felt', 'bingo', (c) => '%bingo.' + BINGO[c] + '(', ')'], ['Gel Flow', 'brush', 'flow', (c) => '#.,' + c + '.,', '.,'],
  ];
  const mixHex = (a, b, t) => { const p = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16)), x = p(a), y = p(b); return '#' + x.map((v, i) => ('0' + Math.round(v + (y[i] - v) * t).toString(16)).slice(-2)).join(''); };
  let penUid = 0;
  // one pen: a barrel, a grip in the chosen color, the nib, and a short mark that looks like what the pen writes
  function penSvg(nib, look, col) {
    const u = 'pn' + (++penUid), lt = mixHex(col, '#ffffff', 0.45), dk = mixHex(col, '#000000', 0.28), nibs = {
      chisel: '<path d="M21 31h14l-2 16-10-3z" fill="' + col + '"/><path d="M23 33h4l-1 9z" fill="#fff" opacity=".35"/>',
      fine: '<path d="M23 31h10l-5 19z" fill="' + col + '"/><path d="M25 33h2l-1 8z" fill="#fff" opacity=".4"/>',
      felt: '<path d="M21 31h14v9a7 7 0 0 1-14 0z" fill="' + col + '"/><path d="M24 33h3v6h-3z" fill="#fff" opacity=".35"/>',
      brush: '<path d="M21 31h14c0 8-3.5 14-7 19-3.5-5-7-11-7-19z" fill="' + col + '"/><path d="M24 33h3c0 5-1 9-2.5 12-.4-4-.5-8-.5-12z" fill="#fff" opacity=".35"/>',
    };
    const W = 18, H = 54;
    const marks = {
      wash: '<rect x="2" y="3" width="52" height="9" rx="1.5" fill="' + col + '" opacity=".55"/>',
      under: '<rect x="2" y="9" width="52" height="3.6" rx="1.8" fill="' + col + '"/>',
      strike: '<rect x="2" y="6.4" width="52" height="3.2" rx="1.6" fill="' + col + '"/>',
      box: '<rect x="3" y="2.5" width="50" height="10" rx="2" fill="none" stroke="' + col + '" stroke-width="2.4"/>',
      lens: '<rect x="2" y="2" width="52" height="11" rx="5.5" fill="url(#' + u + 'a)"/><rect x="5" y="3.4" width="46" height="3.6" rx="1.8" fill="#fff" opacity=".6"/>',
      cut: '<path d="M2 3h52v2.2l-1.6 1.4 1.6 1.4v1.6l-1.6 1.4 1.6 1.4V13H2v-2l1.6-1.4L2 8.2V6.6l1.6-1.4L2 3.8z" fill="' + col + '"/>',
      rough: '<path d="M2 5l6-2 8 1.4 9-1.6 10 1.6 9-1.4 8 1.6v8l-9 1-9-1.4-10 1.4-9-1.2-6 1z" fill="' + col + '" opacity=".8"/>',
      glow: '<rect x="4" y="4" width="48" height="8" rx="4" fill="' + col + '" filter="url(#' + u + 'f)"/><rect x="10" y="6.5" width="36" height="3" rx="1.5" fill="#fff" opacity=".75"/>',
      bubble: '<rect x="2" y="2" width="52" height="11" rx="5.5" fill="' + col + '"/><rect x="6" y="3.4" width="44" height="3.4" rx="1.7" fill="#fff" opacity=".55"/>',
      rim: '<rect x="2.8" y="2.8" width="50.4" height="9.4" rx="4.7" fill="' + col + '" opacity=".22"/><rect x="2.8" y="2.8" width="50.4" height="9.4" rx="4.7" fill="none" stroke="' + col + '" stroke-width="2"/><rect x="5" y="5" width="46" height="5" rx="2.5" fill="none" stroke="#fff" stroke-width=".8" opacity=".5"/>',
      aero: '<rect x="2" y="2" width="52" height="11" rx="3.5" fill="url(#' + u + 'a)" stroke="' + dk + '" stroke-width=".9"/><path d="M3 3.2h50a2 2 0 0 1 2 2v1.6c-9 2.6-45 2.6-54 0V5.2a2 2 0 0 1 2-2z" fill="#fff" opacity=".5"/>',
      aqua: '<rect x="2" y="2" width="52" height="11" rx="5.5" fill="url(#' + u + 'r)"/><ellipse cx="17" cy="5.2" rx="11" ry="2.1" fill="#fff" opacity=".7"/>',
      bingo: '<rect x="2" y="2" width="52" height="11" rx="2" fill="' + col + '"/><circle cx="2" cy="7.5" r="2.6" fill="var(--pop)"/><circle cx="54" cy="7.5" r="2.6" fill="var(--pop)"/>' + [12, 20, 28, 36, 44].map((x) => '<circle cx="' + x + '" cy="7.5" r="1.5" fill="#fff" opacity=".6"/>').join(''),
      flow: '<path d="M3 8c5-7 8 7 13 0s8 7 13 0 8 7 13 0 8 5 11 1" fill="none" stroke="' + col + '" stroke-width="5" stroke-linecap="round"/><path d="M3 7c5-7 8 7 13 0s8 7 13 0 8 7 13 0 8 5 11 1" fill="none" stroke="#fff" stroke-width="1.3" stroke-linecap="round" opacity=".45"/>',
    };
    return '<svg viewBox="0 0 ' + 56 + ' ' + 68 + '" width="56" height="68" aria-hidden="true"><defs><linearGradient id="' + u + 'b" x1="0" x2="1"><stop offset="0" stop-color="#d7dbe3"/><stop offset=".55" stop-color="#9aa3b2"/><stop offset="1" stop-color="#6a7283"/></linearGradient><linearGradient id="' + u + 'a" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="' + lt + '"/><stop offset="1" stop-color="' + col + '"/></linearGradient><radialGradient id="' + u + 'r" cx=".3" cy=".25" r=".9"><stop offset="0" stop-color="' + lt + '"/><stop offset="1" stop-color="' + col + '"/></radialGradient><filter id="' + u + 'f" x="-20%" y="-80%" width="140%" height="260%"><feGaussianBlur stdDeviation="2.2"/></filter></defs>' +
      '<g transform="translate(6 -2) rotate(-24 28 30) scale(.74)"><rect x="21" y="2" width="14" height="30" rx="3" fill="url(#' + u + 'b)"/><rect x="21" y="24" width="14" height="7" fill="' + col + '"/><rect x="21" y="24" width="14" height="2" fill="#000" opacity=".16"/>' + (nibs[nib] || nibs.felt) + '</g>' +
      '<g transform="translate(0 50)">' + (marks[look] || marks.bubble) + '</g></svg>';
  }
  const penPref = () => { try { const o = JSON.parse(localStorage.getItem('hn-pen') || '{}'); return { tip: o.tip || 'Highlight', col: o.col || 'C' }; } catch (e) { return { tip: 'Highlight', col: 'C' }; } };
  function wrap(t, a, b, ph) {
    const s = t.selectionStart, e = t.selectionEnd, sel = t.value.slice(s, e) || ph || 'text';
    t.focus(); t.setRangeText(a + sel + b, s, e, 'end'); t.setSelectionRange(s + a.length, s + a.length + sel.length); t.dispatchEvent(new Event('input', { bubbles: true }));
  }
  function linePre(t, p) { const s = t.selectionStart, ls = t.value.lastIndexOf('\n', s - 1) + 1; t.focus(); t.setRangeText(p, ls, ls, 'end'); t.setSelectionRange(s + p.length, s + p.length); t.dispatchEvent(new Event('input', { bubbles: true })); }
  function stylePicker(btn) {
    const t = $('#body'); if (!t) return;
    let fam = 0, cm = false, pref = penPref(), ptok = 0;
    const ALL = PENS.concat(CHIPPENS), tipOf = () => ALL.find((p) => p[0] === pref.tip) || ALL[0], hlOf = () => HL.find((h) => h[0] === pref.col) || HL[8];
    const tile = (p) => '<button class="tip' + (p[0] === pref.tip ? ' on' : '') + '" data-a="tip" data-tip="' + p[0] + '" title="' + p[0] + '">' + penSvg(p[1], p[2], hlOf()[2]) + '<span>' + p[0] + '</span></button>';
    const save2 = () => { try { localStorage.setItem('hn-pen', JSON.stringify(pref)); } catch (e) { /* not saved */ } };
    const preview = async (root) => {
      const box = root.querySelector('.penprev'); if (!box) return; const p = tipOf(), tok = ++ptok, src = p[3](pref.col) + 'Sample words' + p[4];
      box.textContent = src; try { const out = await window.HNKeydown.render(src); if (tok === ptok && box.isConnected) { box.replaceChildren(out); try { window.HNKeydown.fix(out); } catch (e) { /* colors stay */ } } } catch (e) { /* plain text stays */ }
    };
    const draw = (el) => {
      const f = FAMS[fam], codes = f[2] === 'HL' ? HL.map((h) => h[0]) : f[2].split(' '), h = hlOf();
      el.innerHTML = '<div class="cap">Highlighters</div><div class="tray t4">' + PENS.map(tile).join('') + '</div>' +
        '<div class="cap">Chip pens</div><div class="tray t3">' + CHIPPENS.map(tile).join('') + '</div>' +
        '<div class="cap">Color</div><button class="cmenu" data-a="cm" aria-expanded="' + cm + '"><i style="--c:' + h[2] + '"></i><b>' + h[1] + '</b><em>' + h[0] + '</em><span class="chev' + (cm ? ' up' : '') + '">' + ico('chev', 14) + '</span></button>' +
        (cm ? '<div class="cgrid">' + HL.map((x) => '<button data-a="col" data-c="' + x[0] + '" style="--c:' + x[2] + '" class="' + (x[0] === pref.col ? 'on' : '') + '" title="' + x[1] + '" aria-label="' + x[1] + '"></button>').join('') + '</div>' : '') +
        '<div class="penprev" aria-label="Preview"></div><div class="penrow"><button class="btn solid" data-a="apply">' + ico('check', 16) + 'Apply ' + tipOf()[0] + '</button></div><hr>' +
        '<div class="cap">Modules</div><div class="codes"><button data-a="mod" data-m="int" title="Turns on tooltips, expandable text, copy chips, flashcards, slides, folds, tabs, polls and more">{import int} Interactive</button></div><hr>' +
        '<div class="cap">More chips</div><div class="fam">' + FAMS.map((x, i) => '<button data-a="fam" data-i="' + i + '" class="' + (i === fam ? 'on' : '') + '">' + x[0] + '</button>').join('') + '</div><div class="codes">' + codes.map((c) => '<button data-a="chip" data-c="' + c + '">' + c + '</button>').join('') + '</div>';
      preview(el);
    };
    const el = pop(btn, '', (a, b, root) => {
      if (a === 'tip') { pref.tip = b.dataset.tip; save2(); draw(root); }
      else if (a === 'cm') { cm = !cm; draw(root); }
      else if (a === 'col') { pref.col = b.dataset.c; cm = false; save2(); draw(root); }
      else if (a === 'apply') { const p = tipOf(); wrap(t, p[3](pref.col), p[4], 'text'); closeAll(); }
      else if (a === 'fam') { fam = +b.dataset.i; draw(root); }
      else if (a === 'mod') { const line = '{import ' + b.dataset.m + '}'; if (t.value.indexOf(line) !== 0) { t.value = line + '\n' + t.value; t.dispatchEvent(new Event('input', { bubbles: true })); } closeAll(); }
      else if (a === 'chip') { const f = FAMS[fam]; wrap(t, f[1](b.dataset.c), f[2] === 'HL' ? '#' : ')', 'text'); closeAll(); }
    }, 400);
    el.addEventListener('dblclick', (e) => { const b = e.target.closest('[data-a=tip]'); if (b) { const p = tipOf(); wrap(t, p[3](pref.col), p[4], 'text'); closeAll(); } });
    draw(el);
  }

  function outline(btn) {
    const t = $('#body'); if (!t) return;
    const heads = []; let pos = 0;
    t.value.split('\n').forEach((l) => { const m = /^(#{1,6})=? (.+)$/.exec(l); if (m) heads.push({ lvl: m[1].length, text: m[2], pos }); pos += l.length + 1; });
    pop(btn, '<div class="cap">Outline</div>' + (heads.length ? heads.map((h, i) => '<button class="mi" data-a="go" data-i="' + i + '" style="padding-left:' + (10 + (h.lvl - 1) * 14) + 'px">' + esc(h.text) + '</button>').join('') : '<div class="void" style="padding:14px 18px">Add a # heading to see it here!</div>'), (x, b) => {
      const h = heads[+b.dataset.i]; closeAll(); t.focus(); t.setSelectionRange(h.pos, h.pos + h.text.length + h.lvl + 1);
      const lh = parseFloat(getComputedStyle(t).lineHeight) || 24; t.scrollTop = Math.max(0, t.value.slice(0, h.pos).split('\n').length * lh - 80); paintHl();
    }, 260);
  }
  // ---------- events ----------
  document.addEventListener('click', (e) => {
    const t = e.target;
    if (obsClick(t, e)) return;
    const v = t.closest('[data-v]'); if (v) { S.ui.view = v.dataset.v; S.ui.tag = ''; save(); drawShelf(); drawList(); pane('list'); return; }
    const tg = t.closest('[data-t]'); if (tg) { S.ui.tag = S.ui.tag === tg.dataset.t ? '' : tg.dataset.t; save(); drawShelf(); drawList(); pane('list'); return; }
    const c = t.closest('[data-n]'); if (c) { S.ui.sel = c.dataset.n; save(); drawList(); drawPage(); pane('ed'); return; }
    const m = t.closest('[data-m]'); if (m) { S.ui.mode = m.dataset.m; save(); drawPage(); return; }
    const rt = t.closest('[data-rt]'); if (rt) { const n = note(S.ui.sel); n.tags = n.tags.filter((x) => x !== rt.dataset.rt); touch(n); drawAll(); return; }
    const f = t.closest('[data-f]'); if (f) { if (S.ui.mode === 'visual') { visFormat(f.dataset.f); return; } const ta = $('#body'); if (!ta) return; const k = f.dataset.f; if (k === 'style') { stylePicker(f); return; } if (k === 'draw') { window.HNSketch && window.HNSketch.menu(f); return; } if (k === 'outline') { outline(f); return; } if (k === 'b') wrap(ta, '**', '**', 'bold'); else if (k === 'i') wrap(ta, '*', '*', 'italic'); else if (k === 'code') wrap(ta, '`', '`', 'code'); else if (k === 'h1') linePre(ta, '## '); else if (k === 'ul') linePre(ta, '* '); else if (k === 'quote') linePre(ta, '> '); else if (k === 'sub') linePre(ta, '-# '); return; }
    const a = t.closest('[data-a]'); if (!a || a.closest('.pop')) return;
    const act = a.dataset.a, n = note(S.ui.sel);
    if (act === 'newnb') ask('New notebook', '', (name) => { const b = { id: uid(), name, color: SHELF[S.notebooks.length % SHELF.length] }; S.notebooks.push(b); S.ui.view = 'nb:' + b.id; save(); drawAll(); });
    else if (act === 'nbmenu') { const b = nbOf(S.ui.view.slice(3)); if (b) pop(a, '<button class="mi" data-a="ren"><span class="ico">' + ico('edit', 16) + '</span>Rename</button><div class="cap">Spine color</div><div class="sw">' + SHELF.map((c) => '<button data-a="col" data-c="' + c + '" style="--c:' + c + '" class="' + (c === b.color ? 'on' : '') + '" aria-label="Color"></button>').join('') + '</div><hr><button class="mi warn" data-a="delnb"><span class="ico">' + ico('trash', 16) + '</span>Delete notebook</button>', (x, el) => { closeAll(); if (x === 'ren') ask('Rename notebook', b.name, (v2) => { b.name = v2; save(); drawAll(); }); else if (x === 'col') { b.color = el.dataset.c; save(); drawAll(); } else if (x === 'delnb') { if (S.notebooks.length < 2) return toast('Keep at least one notebook'); sure('Delete "' + b.name + '"?', 'Its notes move to another notebook.', 'Delete', () => { const to = S.notebooks.find((y) => y.id !== b.id); S.notes.forEach((q) => { if (q.nb === b.id) q.nb = to.id; }); S.notebooks = S.notebooks.filter((y) => y.id !== b.id); S.ui.view = 'all'; save(); drawAll(); }); } }, 230); }
    else if (act === 'backup') { download('humidnotes-backup.json', JSON.stringify({ app: 'humidnotes', v: 2, notebooks: S.notebooks, notes: S.notes }, null, 1), 'application/json'); toast('Backup saved'); sfx('done'); }
    else if (act === 'import') pickFiles();
    else if (act === 'focus') { document.body.classList.toggle('focus'); drawPage(); sfx('pick'); }
    else if (act === 'tonav') pane('nav'); else if (act === 'tolist') pane(obs() ? 'nav' : 'list');
    else if (act === 'empty') sure('Empty the Trash?', 'These notes will be gone for good.', 'Empty', () => { S.notes = S.notes.filter((q) => !q.trashed); S.ui.sel = ''; save(); drawAll(); });
    else if (n && act === 'pin') { n.pinned = !n.pinned; touch(n); drawAll(); sfx('pin'); }
    else if (n && act === 'restore') { n.trashed = 0; touch(n); S.ui.view = 'all'; drawAll(); toast('Restored'); sfx('restore'); }
    else if (n && act === 'purge') sure('Delete forever?', 'This note cannot come back.', 'Delete', () => { S.notes = S.notes.filter((q) => q !== n); S.ui.sel = ''; save(); drawAll(); pane('list'); });
    else if (n && act === 'more') pop(a, '<button class="mi" data-a="hist"><span class="ico">' + ico('clock', 16) + '</span>Version history</button><button class="mi" data-a="live"><span class="ico">' + ico('users', 16) + '</span>' + (n.live ? 'Live sharing' : 'Share live') + '</button><hr>' + '<button class="mi" data-a="dup"><span class="ico">' + ico('copy', 16) + '</span>Duplicate</button><button class="mi" data-a="exp"><span class="ico">' + ico('down', 16) + '</span>Export as Keydown file</button><button class="mi" data-a="cp"><span class="ico">' + ico('copy', 16) + '</span>Copy Keydown text</button><button class="mi" data-a="prt"><span class="ico">' + ico('print', 16) + '</span>Print</button><hr><button class="mi warn" data-a="del"><span class="ico">' + ico('trash', 16) + '</span>Move to Trash</button>', (x) => {
      closeAll();
      if (x === 'hist') { if (window.HNCloud) window.HNCloud.history(n); }
      else if (x === 'live') { if (window.HNLive) window.HNLive.share(n); }
      else if (x === 'dup') { const c2 = Object.assign({}, n, { id: uid(), title: (n.title || titleOf(n)) + ' copy', tags: n.tags.slice(), created: Date.now(), updated: Date.now(), pinned: false }); delete c2.live; S.notes.unshift(c2); S.ui.sel = c2.id; save(); drawAll(); }
      else if (x === 'exp') download(fname(n) + '.kd', n.body);
      else if (x === 'cp') { try { navigator.clipboard.writeText(n.body); toast('Copied'); } catch (er) { toast('Copy failed'); } }
      else if (x === 'prt') { if (S.ui.mode === 'edit' || S.ui.mode === 'visual') { S.ui.mode = 'split'; drawPage(); } setTimeout(() => print(), 450); }
      else if (x === 'del') trashNote(n);
    }, 250);
  });
  $('#newbtn').addEventListener('click', (e) => pop((e.detail && e.detail.anchor) || e.currentTarget, '<div class="cap">New note</div>' + Object.entries({ blank: 'Blank note', daily: 'Daily note', meeting: 'Meeting notes', todo: 'To-do list', idea: 'Idea' }).map(([k, l]) => '<button class="mi" data-a="tpl" data-k="' + k + '"><span class="ico">' + ico('note', 16) + '</span>' + l + '</button>').join(''), (x, b) => { closeAll(); newNote(b.dataset.k); }, 220));
  $('#themebtn').addEventListener('click', (e) => themePop((e.detail && e.detail.anchor) || e.currentTarget));
  $('#menu').addEventListener('click', () => pane('nav'));
  $('#q').addEventListener('input', (e) => { S.ui.q = e.target.value; save(); drawList(); pane('list'); });
  document.addEventListener('input', (e) => {
    const t = e.target, n = note(S.ui.sel);
    if (t.id === 'oq') { oq = t.value; drawSearch(); return; }
    if (n && t.id === 'body') { n.body = t.value; paintHl(); touch(n); count(); scheduleView(); clearTimeout(inp.t); inp.t = setTimeout(() => { drawList(); if (obs()) drawRside(); }, 500); }
    else if (n && t.id === 'title') { n.title = t.value; touch(n); clearTimeout(inp.t); inp.t = setTimeout(() => { drawList(); if (obs()) { drawTree(); const tt = document.querySelector('.tab.on > span'); if (tt) tt.textContent = titleOf(n); } }, 400); }
  });
  const inp = {};
  document.addEventListener('scroll', (e) => { if (e.target && e.target.id === 'body') { const h = $('#hl'); if (h) { h.scrollTop = e.target.scrollTop; h.scrollLeft = e.target.scrollLeft; } } }, true);
  document.addEventListener('change', (e) => {
    const t = e.target, n = note(S.ui.sel);
    if (t.id === 'sort') { S.ui.sort = t.value; save(); drawList(); } else if (n && t.id === 'nbsel') { n.nb = t.value; touch(n); drawShelf(); drawList(); }
  });
  document.addEventListener('keydown', (e) => {
    const mod = e.metaKey || e.ctrlKey, n = note(S.ui.sel);
    if (e.target.id === 'tagin' && (e.key === 'Enter' || e.key === ',') && n) { e.preventDefault(); const v = e.target.value.trim().toLowerCase().replace(/[^\w\- ]/g, '').replace(/\s+/g, '-'); if (v && !n.tags.includes(v)) { n.tags.push(v); touch(n); drawAll(); const ti = $('#tagin'); if (ti) ti.focus(); } else e.target.value = ''; return; }
    if (e.key === 'Escape') { closeAll(); return; }
    if (!mod) return;
    const k = e.key.toLowerCase();
    if (k === 'n') { e.preventDefault(); newNote(); }
    else if (k === 'k' && !obs()) { e.preventDefault(); $('#q').focus(); }
    else if ((k === 'o' || k === 'k') && obs()) { e.preventDefault(); const r = $('[data-r=find]'); if (r) r.click(); }
    else if (k === '/') { e.preventDefault(); S.ui.mode = S.ui.mode === 'split' ? 'view' : S.ui.mode === 'view' ? 'edit' : 'split'; save(); drawPage(true); }
    else if ((k === 'b' || k === 'i') && e.target.id === 'body') { e.preventDefault(); if (k === 'b') wrap(e.target, '**', '**', 'bold'); else wrap(e.target, '*', '*', 'italic'); }
  });
  addEventListener('dragover', (e) => { if (e.dataTransfer && [...e.dataTransfer.types].includes('Files')) e.preventDefault(); });
  addEventListener('drop', (e) => { if (e.dataTransfer && e.dataTransfer.files.length) { e.preventDefault(); importFiles(e.dataTransfer.files); } });
  addEventListener('beforeunload', flush);

  document.addEventListener('click', (e) => { const b = e.target.closest('button, .row, .ln, .spine'); if (!b) return; if (b.closest('.pop')) sfx('pick'); else if (!b.matches('[data-a=pin], [data-a=restore], [data-a=focus], #newbtn')) sfx('tap'); });
  const snd = $('#sndbtn'), paintSnd = () => { snd.innerHTML = ico(soundOn ? 'vol' : 'voloff'); snd.classList.toggle('on', soundOn); snd.setAttribute('aria-pressed', String(soundOn)); const rs = $('#rsnd'); if (rs) { rs.innerHTML = ico(soundOn ? 'vol' : 'voloff', 19); rs.classList.toggle('on', soundOn); rs.title = soundOn ? 'Sounds are on' : 'Sounds are off'; } snd.title = soundOn ? 'Sounds are on' : 'Sounds are off'; };
  snd.addEventListener('click', () => { soundOn = !soundOn; try { localStorage.setItem('hn-sound', soundOn ? 'on' : 'off'); } catch (e) { /* ok */ } paintSnd(); if (soundOn) sfx('done'); });
  paintSnd();
  // Lib, the helper bear: loaded the first time he is asked for (the button, Ctrl Shift L, or the button inside Recall), then he lives in his own panel
  let libLoading = null;
  function openLib() {
    const ui = window.Flowbin && window.Flowbin.ui;
    if (ui && ui.libQuick) { ui.libQuick(); return; }
    if (libLoading) return;
    toast('Waking Lib up...');
    libLoading = new Promise((ok, no) => { const sc = document.createElement('script'); sc.src = '/lib/lib.js?v=20261219p'; sc.onload = ok; sc.onerror = no; document.head.append(sc); });
    libLoading.then(() => { const u = window.Flowbin && window.Flowbin.ui; if (u && u.libQuick) u.libQuick(); }).catch(() => { libLoading = null; toast('Lib could not load. Check your connection!'); });
  }
  $('#libbtn').innerHTML = ico('bot');
  $('#libbtn').addEventListener('click', openLib);
  window.HNOpenLib = openLib; window.HNToast = toast;
  // Ctrl J opens Recall (recall.js, search for every Keydown style); Lib is the ribbon button, the button inside Recall, or Ctrl Shift L
  document.addEventListener('keydown', (e) => { if ((e.metaKey || e.ctrlKey) && e.shiftKey && e.key.toLowerCase() === 'l') { e.preventDefault(); openLib(); } });
  paintIcons(); drawRibbon();
  $('#menu').innerHTML = ico('menu'); $('#themebtn').innerHTML = ico('theme');
  $('#q').value = S.ui.q;
  if (!S.ui.sel || !note(S.ui.sel)) { const r = visible(); S.ui.sel = r[0] ? r[0].id : ''; }
  drawAll();
  window.Humidnotes = { state: () => S, newNote, note, touch, save, flush, drawAll, drawPage, drawList, drawShelf, drawRead, drawRside, paintHl, count, titleOf, pane, pop, dialog, closeAll, ask, sure, toast, ico, esc, uid, ago, paintIcons, obs, sfx, isOpen: (id) => S.ui.sel === id };
  document.dispatchEvent(new Event('hn-ready'));
})();
