/* Pally Keydown Insert: ask Lib for a Keydown look ("glossy green button"), pick a style and a color, type the words, and it lands on the page as one Chip
   you can resize. Disassemble turns the chip into a group of normal shapes and text. Unlicense. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro, PL = window.PL; if (!P || !PL) return;
  var $ = function (id) { return document.getElementById(id); };
  var ON_CLOUD = location.hostname === 'pally.radii-office.com' || (location.hostname === 'localhost' && location.port === '8787');
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
  function toast(m) { if (X && X.toast) X.toast(m); }

  /* ---------- the catalog Lib knows ---------- */
  var cat = null, loading = null;
  function loadCatalog() {
    if (cat) return Promise.resolve(cat); if (loading) return loading;
    loading = new Promise(function (ok, no) {
      var go = function () { var list = (window.FBKDCAT || []).filter(function (r) { return r[1] !== 'Blocks'; }).map(function (r) { return { name: r[0], cat: r[1], codes: r[2] }; });
        var BC = ['blue', 'sky', 'teal', 'green', 'lime', 'yellow', 'orange', 'red', 'pink', 'purple', 'indigo', 'gray'], BS = ['soft', 'solid', 'outline', 'dashed', 'pill', 'square', 'tag', 'glow', 'gradient', 'glass', 'dot'];
        BS.forEach(function (s) { list.push({ name: s + ' badge', cat: 'Badges', codes: BC.map(function (c) { return '{badge text | ' + c + ' | ' + s + '}'; }) }); });
        list.forEach(function (e) { e.words = norm(e.name + ' ' + e.cat); }); cat = list; ok(cat); };
      if (window.FBKDCAT) return go(); var s = document.createElement('script'); s.src = ON_CLOUD ? 'kdcatalog.js?v=1' : '../flowbin/kdcatalog.js?v=1'; s.onload = go; s.onerror = function () { no(new Error('Lib could not open his book')); }; document.head.appendChild(s);
    });
    return loading;
  }
  function norm(s) { return String(s).toLowerCase().replace(/[^a-z0-9 ]+/g, ' ').replace(/\s+/g, ' ').trim(); }
  var SYN = { glossy: ['gel', 'aero', 'glass', 'gloss', 'jelly', 'bubble'], shiny: ['gel', 'aero', 'gloss', 'glass'], gloss: ['gel', 'aero', 'glass'], glass: ['glass', 'aero', 'gel'], button: ['chip', 'label', 'keycap', 'tab'], buttons: ['chip', 'label', 'keycap'], pill: ['bubble', 'chip', 'orb'], round: ['orb', 'bubble', 'drop'], circle: ['orb', 'bubble'], bubble: ['bubble', 'orb', 'pop'], badge: ['badge', 'label', 'tag'], label: ['label', 'tag', 'ticket'], tag: ['tag', 'ticket', 'label', 'flag'], sticker: ['label', 'tag', 'flag'], highlight: ['highlight', 'marker', 'annotate', 'pens'], marker: ['highlight', 'marker', 'pens'], pen: ['pens', 'annotate', 'marker'], underline: ['underline', 'marks'], strike: ['strike'], neon: ['neon', 'glow'], glow: ['glow', 'neon', 'orb'], retro: ['retro', 'pixel', 'old'], soft: ['soft', 'jelly', 'gel'], bouncy: ['jelly'], squishy: ['jelly'], jelly: ['jelly'], key: ['keycap', 'keys'], keyboard: ['keycap', 'keys'], ticket: ['ticket'], speech: ['speech', 'bubble'], flag: ['flag'], fold: ['dogear', 'dogears'], corner: ['corner', 'brackets', 'dogears'], windows: ['aero'], vista: ['aero'], text: ['text', 'effects'], effect: ['effects', 'text'], fancy: ['unique', 'effects'], plain: ['flat', 'soft'], flat: ['flat', 'plain'], cute: ['bubble', 'jelly', 'orb'], cool: ['neon', 'glass', 'aero'] };
  var COLORS = { red: 'R', orange: 'O', gold: 'GL', amber: 'GL', yellow: 'Y', lime: 'L', green: 'G', turquoise: 'TU', teal: 'T', cyan: 'C', aqua: 'C', sky: 'SK', blue: 'B', indigo: 'I', violet: 'V', purple: 'PR', pink: 'PK', magenta: 'MG', white: 'W', silver: 'SL', gray: 'SL', grey: 'SL', black: 'BK', forest: 'FG', dark: 'D' };
  var HEX = { R: '#ef4444', RD: '#ef4444', O: '#f97316', OR: '#f97316', GL: '#eab308', AM: '#f59e0b', Y: '#facc15', L: '#84cc16', LM: '#84cc16', G: '#22c55e', TU: '#14b8a6', T: '#0d9488', AQ: '#2dd4bf', C: '#06b6d4', SK: '#38bdf8', B: '#3b82f6', I: '#6366f1', V: '#8b5cf6', P: '#a855f7', PR: '#a855f7', K: '#ec4899', PK: '#ec4899', M: '#d946ef', MG: '#d946ef', W: '#ffffff', SL: '#94a3b8', S: '#94a3b8', F: '#166534', FG: '#166534', D: '#475569', BK: '#111827', red: '#ef4444', orange: '#f97316', yellow: '#facc15', lime: '#84cc16', green: '#22c55e', teal: '#14b8a6', sky: '#38bdf8', blue: '#3b82f6', indigo: '#6366f1', purple: '#a855f7', pink: '#ec4899', gray: '#94a3b8' };
  function letterOf(code) { var m = /^\{badge text \| ([a-z]+) \|/.exec(code); if (m) return m[1]; m = /[A-Z]{1,2}/.exec(code.replace(/text/g, '')); return m ? m[0] : ''; }
  /* Lib's search: words of the request (and what they usually mean) against names and shelves */
  function search(q) {
    var t = norm(q).split(' ').filter(Boolean), want = null; if (!t.length) return { list: cat.filter(function (e) { return e.cat === 'Aero chips' || e.cat === 'Orbs and bubbles' || e.cat === 'Gel and glass'; }).slice(0, 18), color: null };
    t.forEach(function (w) { if (COLORS[w]) want = COLORS[w]; });
    var words = t.filter(function (w) { return !COLORS[w]; }), ex = []; words.forEach(function (w) { ex.push(w); (SYN[w] || []).forEach(function (s) { ex.push(s); }); });
    var res = cat.map(function (e) { var sc = 0, hay = ' ' + e.words + ' '; words.forEach(function (w) { if (hay.indexOf(' ' + w) >= 0) sc += 4; else if (hay.indexOf(w) >= 0) sc += 2; }); ex.forEach(function (w) { if (hay.indexOf(' ' + w) >= 0) sc += 1.5; else if (w.length > 3 && hay.indexOf(w) >= 0) sc += 0.6; }); if (e.cat === 'Aero chips' || e.cat === 'Orbs and bubbles' || e.cat === 'Gel and glass') sc += sc ? 0.3 : 0; if (want && e.codes.some(function (c) { return letterOf(c) === want; })) sc += sc ? 1 : 0.2; return { e: e, sc: sc }; }).filter(function (x) { return x.sc > 0; }).sort(function (a, b) { return b.sc - a.sc; });
    return { list: res.slice(0, 18).map(function (x) { return x.e; }), color: want };
  }
  function codeFor(e, color) { var c = null; if (color) c = e.codes.filter(function (x) { return letterOf(x) === color; })[0]; return c || e.codes[Math.min(e.codes.length - 1, Math.floor(e.codes.length / 3))] || e.codes[0]; }

  /* ---------- Lib the bear ---------- */
  var BEAR = '<svg viewBox="0 0 48 48" width="40" height="40"><circle cx="11" cy="12" r="7" fill="#b9733b"/><circle cx="37" cy="12" r="7" fill="#b9733b"/><circle cx="11" cy="12" r="3.4" fill="#f3c9a0"/><circle cx="37" cy="12" r="3.4" fill="#f3c9a0"/><circle cx="24" cy="26" r="17" fill="#c98448"/><ellipse cx="24" cy="31" rx="8.5" ry="6.5" fill="#f3c9a0"/><ellipse cx="24" cy="28.5" rx="3" ry="2.1" fill="#3b2314"/><circle cx="17.5" cy="22" r="2.2" fill="#3b2314"/><circle cx="30.5" cy="22" r="2.2" fill="#3b2314"/><circle cx="18.2" cy="21.3" r=".7" fill="#fff"/><circle cx="31.2" cy="21.3" r=".7" fill="#fff"/><path d="M21 33.5q3 2.6 6 0" fill="none" stroke="#3b2314" stroke-width="1.5" stroke-linecap="round"/></svg>';

  /* ---------- the window ---------- */
  var win = null, st = { q: '', list: [], sel: null, color: null, text: 'Hello', size: 100, replace: null, busy: 0 };
  function previewHtml(code, text) { try { return PL.kdRender(code, text || 'Aa').html; } catch (e) { return esc(text || 'Aa'); } }
  function render() {
    if (!win) return; var b = win.querySelector('.kdb'), hasKd = !!(window.Keydown && window.Keydown.render);
    var msg = !st.list.length && st.q ? 'Hmm, my shelves have nothing like that. Try another word, like glossy, bubble, badge, neon or highlight!' : st.q ? 'I found ' + st.list.length + ' style' + (st.list.length === 1 ? '' : 's') + ' for you! Pick one!' : 'Hi, I am Lib! Tell me the look you want, like "glossy green button", and I will find a Keydown style!';
    var cards = st.list.map(function (e, i) { var code = codeFor(e, st.color || (st.sel && st.sel === e ? st.color : null)); return '<button type="button" class="kdc' + (st.sel === e ? ' on' : '') + '" data-i="' + i + '"><span class="kdp">' + (hasKd ? previewHtml(code, st.text || 'Aa') : '') + '</span><b>' + esc(e.name) + '</b><small>' + esc(e.cat) + '</small></button>'; }).join('');
    var sel = st.sel, colors = sel ? sel.codes.map(function (c) { return [letterOf(c), c]; }).filter(function (x) { return x[0]; }) : [];
    var cur = sel ? (st.color || letterOf(codeFor(sel, null))) : null;
    b.innerHTML = '<div class="kdlib">' + BEAR + '<p>' + esc(msg) + '</p></div><div class="kdsrch"><input type="search" id="kdq" placeholder="Ask Lib: glossy green button, neon tag, highlight..." value="' + esc(st.q) + '" autocomplete="off"></div>'
      + '<div class="kdgrid">' + (cards || '') + '</div>'
      + (sel ? '<div class="kdpick"><h6>' + esc(sel.name) + '</h6><label class="kdr">Words<input type="text" id="kdt" maxlength="40" value="' + esc(st.text) + '"></label>'
        + (colors.length > 1 ? '<div class="kdr">Color<span class="kdcol">' + colors.map(function (c) { return '<button type="button" data-c="' + esc(c[0]) + '" class="' + (c[0] === cur ? 'on' : '') + '" title="' + esc(c[0]) + '" style="background:' + (HEX[c[0]] || '#888') + '"></button>'; }).join('') + '</span></div>' : '')
        + '<label class="kdr">Size<input type="range" id="kds" min="30" max="400" value="' + st.size + '"><i>' + st.size + '%</i></label>'
        + '<div class="kdbtns"><button type="button" class="tb pri" id="kdgo">' + (st.replace ? 'Use this style' : 'Insert as a chip') + '</button>' + (st.replace ? '' : '<button type="button" class="tb" id="kdsep">Insert as pieces</button>') + '</div><p class="kdnote">A chip is one element you can resize. Disassemble it later to move every piece!</p></div>' : '');
    wire();
  }
  function wire() {
    var q = win.querySelector('#kdq'); if (q) { q.oninput = function () { st.q = q.value; var r = search(st.q); st.list = r.list; st.color = r.color; if (st.sel && st.list.indexOf(st.sel) < 0) st.sel = null; refreshList(); }; q.onkeydown = function (e) { if (e.key === 'Enter' && st.list[0] && !st.sel) { pick(st.list[0]); } }; }
    win.querySelectorAll('.kdc').forEach(function (b) { b.onclick = function () { pick(st.list[+b.dataset.i]); }; });
    var t = win.querySelector('#kdt'); if (t) t.oninput = function () { st.text = t.value; refreshPreviews(); };
    win.querySelectorAll('.kdcol button').forEach(function (b) { b.onclick = function () { st.color = b.dataset.c; render(); }; });
    var s = win.querySelector('#kds'); if (s) s.oninput = function () { st.size = +s.value; s.nextSibling.textContent = st.size + '%'; };
    var go = win.querySelector('#kdgo'); if (go) go.onclick = function () { insert(false); }; var sp = win.querySelector('#kdsep'); if (sp) sp.onclick = function () { insert(true); };
  }
  function refreshList() { var keep = win.querySelector('#kdq').selectionStart, qv = win.querySelector('#kdq').value; render(); var q = win.querySelector('#kdq'); q.focus(); try { q.setSelectionRange(keep, keep); } catch (e) { } }
  function refreshPreviews() { win.querySelectorAll('.kdc').forEach(function (b) { var e = st.list[+b.dataset.i], code = codeFor(e, st.color); b.querySelector('.kdp').innerHTML = previewHtml(code, st.text || 'Aa'); }); }
  function pick(e) { st.sel = e; var letters = e.codes.map(letterOf); if (!st.color || letters.indexOf(st.color) < 0) st.color = letterOf(codeFor(e, st.color)); render(); var t = win.querySelector('#kdt'); if (t) { t.focus(); t.select(); } }
  function insert(pieces) {
    if (!st.sel || st.busy) return; var e0 = st.sel, code = codeFor(e0, st.color), text = st.text || 'Aa'; st.busy = 1; toast('Lib is building your chip...');
    PL.kdChip(code, text, { name: e0.name, scale: 1 }).then(function (chip) {
      var p = pg(), base = p.wb ? 1000 : Math.min(p.w, p.h), sc = (base * 0.075 / chip.H0) * st.size / 100;
      chip.w = Math.max(8, Math.round(chip.W0 * sc)); chip.h = Math.max(8, Math.round(chip.H0 * sc));
      if (st.replace) { var old = p.els.filter(function (x) { return x.id === st.replace; })[0]; if (old) { var s0 = old.h / (old.H0 || old.h); chip.w = Math.round(chip.W0 * s0); chip.h = Math.round(chip.H0 * s0); Object.assign(old, { parts: chip.parts, W0: chip.W0, H0: chip.H0, w: chip.w, h: chip.h, kd: chip.kd, name: chip.name }); P.drawPage(); P.commit(); P.select([old.id]); P.render && P.render(); toast('Style changed!'); st.replace = null; close(); return; } }
      P.addEl(chip); if (pieces) { disassemble(chip.id); toast('Inserted as grouped pieces!'); } else toast('Chip inserted! Resize it, or Disassemble it to tinker!');
    }).catch(function (err) { toast(err.message || 'That did not work!'); }).then(function () { st.busy = 0; });
  }
  function open(opts) {
    opts = opts || {}; st.replace = opts.replace || null;
    if (!win) {
      win = document.createElement('div'); win.className = 'kdi'; win.innerHTML = '<div class="kdh"><b>Keydown Insert</b><button type="button" title="Close" aria-label="Close">×</button></div><div class="kdb"></div>'; document.body.appendChild(win);
      win.querySelector('.kdh button').onclick = close; var hd = win.querySelector('.kdh');
      hd.addEventListener('pointerdown', function (ev) { if (ev.target.closest('button')) return; var r = win.getBoundingClientRect(), sx = ev.clientX, sy = ev.clientY; hd.setPointerCapture(ev.pointerId); var mv = function (e) { win.style.left = clamp(r.left + e.clientX - sx, 0, innerWidth - 80) + 'px'; win.style.top = clamp(r.top + e.clientY - sy, 0, innerHeight - 40) + 'px'; win.style.right = 'auto'; }; var up = function () { hd.removeEventListener('pointermove', mv); hd.removeEventListener('pointerup', up); }; hd.addEventListener('pointermove', mv); hd.addEventListener('pointerup', up); });
    }
    win.hidden = false; win.querySelector('.kdb').innerHTML = '<div class="kdlib">' + BEAR + '<p>Lib is opening his book...</p></div>';
    Promise.all([loadCatalog(), window.KDText ? KDText.ready() : Promise.reject(new Error('Keydown is not here'))]).then(function () { var r = search(st.q); st.list = r.list; st.color = r.color || st.color; render(); var q = win.querySelector('#kdq'); if (q) q.focus(); }).catch(function (err) { win.querySelector('.kdb').innerHTML = '<div class="kdlib">' + BEAR + '<p>' + esc(err.message || 'I could not open my book!') + ' Check your connection and try again!</p></div>'; });
  }
  function close() { if (win) win.hidden = true; st.replace = null; }
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && win && !win.hidden && !document.querySelector('.pro-pop')) close(); });

  /* ---------- chips on the page ---------- */
  function disassemble(id) {
    var p = pg(), ids = id ? [id] : P.sel(), done = [];
    ids.forEach(function (i) { var at = p.els.map(function (x) { return x.id; }).indexOf(i), e = p.els[at]; if (!e || e.type !== 'chip') return; var parts = PL.chipExpand(e); p.els.splice.apply(p.els, [at, 1].concat(parts)); parts.forEach(function (q) { done.push(q.id); }); });
    if (!done.length) { toast('Pick a chip first!'); return; } P.drawPage(); P.commit(); P.select(done); P.render && P.render(); return done;
  }
  function editText(anchor) {
    var e = pg().els.filter(function (x) { return P.sel().indexOf(x.id) >= 0 && x.type === 'chip'; })[0]; if (!e || !e.kd) return;
    X.open(anchor, '<h5>Chip words</h5><label>Words<input type="text" id="kdw" maxlength="40" value="' + esc(e.kd.text || '') + '"></label><button class="pro-go" id="kdwg">Change the words</button>', function (p) {
      var inp = p.querySelector('#kdw'), go = function () { var txt = inp.value || 'Aa'; PL.kdChip(e.kd.code, txt, { name: e.name }).then(function (n) { var s0 = e.h / e.H0; Object.assign(e, { parts: n.parts, W0: n.W0, H0: n.H0, w: Math.round(n.W0 * s0), h: Math.round(n.H0 * s0), kd: n.kd }); P.drawPage(); P.commit(); P.select([e.id]); P.render && P.render(); var q = document.querySelector('.pro-pop'); if (q) q.classList.add('out'); }).catch(function (er) { toast(er.message || 'That did not work!'); }); };
      p.querySelector('#kdwg').onclick = go; inp.onkeydown = function (ev) { if (ev.key === 'Enter') go(); }; setTimeout(function () { inp.focus(); inp.select(); }, 60);
    });
  }
  function restyle() { var e = pg().els.filter(function (x) { return P.sel().indexOf(x.id) >= 0 && x.type === 'chip'; })[0]; if (!e) return; st.text = (e.kd && e.kd.text) || 'Hello'; st.sel = null; open({ replace: e.id }); }
  if (X && X.btn) X.btn('auto', 'Keydown Insert', function () { open(); });
  window.PallyChip = { open: open, close: close, disassemble: disassemble, editText: editText, restyle: restyle };
})();
