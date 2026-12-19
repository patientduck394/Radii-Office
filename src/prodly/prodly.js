/* Prodly: describe what you want to do, get software that fits, with the reasons. Uncopyright (public domain). */
(function () {
  'use strict';
  var D = window.PRODLY_DATA, $ = function (id) { return document.getElementById(id); };
  var COLORS = [['red', '#ff3b4e'], ['orange', '#ff8a1f'], ['yellow', '#ffd60a'], ['green', '#30d158'], ['cyan', '#22d3ee'], ['blue', '#3b82f6'], ['purple', '#a855f7'], ['magenta', '#e81ce8'], ['fuchsia', '#ff2e93']];
  var PLAT = { web: 'In the browser', win: 'Windows', mac: 'Mac', linux: 'Linux', ios: 'iPhone and iPad', android: 'Android' };
  var PRICE = { free: 'Free', oss: 'Free and open source', freemium: 'Free to start', paid: 'Paid' };
  var LEVEL = { 1: 'Easy to pick up', 2: 'Takes a little learning', 3: 'For experienced people' };
  var store = { get: function (k, d) { try { var v = localStorage.getItem('prodly_' + k); return v == null ? d : JSON.parse(v); } catch (e) { return d; } }, set: function (k, v) { try { localStorage.setItem('prodly_' + k, JSON.stringify(v)); } catch (e) { /* private mode */ } } };
  var state = { plat: [], free: false, level: 3, who: 'any', saved: store.get('saved', []).filter(function (i) { return D[i]; }) };

  // ---- look: all nine accent colors are used together. Every topic gets one of them, every badge another.
  function hue(i) { return COLORS[((i % 9) + 9) % 9][1]; }
  var cats = []; D.forEach(function (p) { if (cats.indexOf(p.cat) < 0) cats.push(p.cat); });
  function catColor(c) { return hue(cats.indexOf(c) * 4 + 1); }
  (function () { var d = new Date(); $('date').textContent = d.toLocaleDateString(undefined, { weekday: 'long', month: 'long', day: 'numeric' }); })();
  var BL = document.querySelectorAll('.blobs i'); COLORS.forEach(function (c, i) { if (BL[i]) BL[i].style.background = c[1]; });
  // the topic strip under the masthead
  cats.forEach(function (c) { var b = document.createElement('button'); b.type = 'button'; b.className = 'sec'; b.style.setProperty('--c', catColor(c)); b.innerHTML = '<i></i>'; b.appendChild(document.createTextNode(c)); b.onclick = function () { run('', c); }; $('sections').appendChild(b); });

  // the button fills from the pointer
  document.addEventListener('pointermove', function (e) { var b = e.target.closest && e.target.closest('.liquid-btn'); if (!b) return; var r = b.getBoundingClientRect(); b.style.setProperty('--x', (e.clientX - r.left) + 'px'); b.style.setProperty('--y', (e.clientY - r.top) + 'px'); });

  // the changing word in the heading
  var words = ['get done', 'build', 'write', 'organize', 'design', 'learn', 'record', 'protect', 'automate', 'share'], wi = 0;
  setInterval(function () { var f = $('flow'); if (document.activeElement === $('q') && $('q').value) return; f.classList.add('out'); setTimeout(function () { wi = (wi + 1) % words.length; f.textContent = words[wi]; f.classList.remove('out'); }, 420); }, 2800);

  // ---- filters
  function chip(label, on, fn) { var b = document.createElement('button'); b.type = 'button'; b.className = 'chip'; b.textContent = label; b.setAttribute('aria-pressed', String(!!on)); b.onclick = function () { fn(b); }; return b; }
  function group(title) { var g = document.createElement('div'); g.className = 'fgroup'; var s = document.createElement('span'); s.textContent = title; g.appendChild(s); $('filters').appendChild(g); return g; }
  (function buildFilters() {
    var g = group('Works on');
    Object.keys(PLAT).forEach(function (k) { g.appendChild(chip(PLAT[k], false, function (b) { var i = state.plat.indexOf(k); if (i < 0) state.plat.push(k); else state.plat.splice(i, 1); b.setAttribute('aria-pressed', String(i < 0)); })); });
    var p = group('Price'); p.appendChild(chip('Free or open source only', false, function (b) { state.free = !state.free; b.setAttribute('aria-pressed', String(state.free)); }));
    var l = group('Skill'); var lv = [[1, 'Beginner friendly'], [2, 'Happy to learn'], [3, 'Anything goes']], lb = [];
    lv.forEach(function (x) { var c = chip(x[1], x[0] === 3, function () { state.level = x[0]; lb.forEach(function (q, j) { q.setAttribute('aria-pressed', String(lv[j][0] === x[0])); }); }); lb.push(c); l.appendChild(c); });
    var w = group('For'); var wv = [['any', 'Anyone'], ['solo', 'Just me'], ['team', 'A team']], wb = [];
    wv.forEach(function (x) { var c = chip(x[1], x[0] === 'any', function () { state.who = x[0]; wb.forEach(function (q, j) { q.setAttribute('aria-pressed', String(wv[j][0] === x[0])); }); }); wb.push(c); w.appendChild(c); });
  })();

  // ---- the matching: words in your sentence against names, tags, topics and descriptions
  var STOP = 'a an and the to for of in on at my me i we you want need like with that is it be can do how what some something something to get make use using app apps tool tools software program good best easy simple help looking find need want would please that this are or but so just really very also into from your our their'.split(' ');
  var SYN = { picture: 'photo image', pictures: 'photo image', photo: 'image design', photos: 'image', draw: 'drawing illustration', paint: 'painting', movie: 'video', movies: 'video', film: 'video', youtube: 'video', stream: 'streaming', podcast: 'audio', song: 'music', songs: 'music', beat: 'music', code: 'programming', coding: 'programming', develop: 'programming', developer: 'programming', website: 'web hosting', site: 'website', blog: 'writing', book: 'writing', novel: 'writing', essay: 'writing', paper: 'research writing', school: 'students learning', study: 'learning students', homework: 'students', todo: 'tasks', list: 'tasks', remind: 'reminders', schedule: 'calendar scheduling', meeting: 'meetings calls', meet: 'meetings', call: 'calls video', talk: 'chat', message: 'messaging chat', texting: 'messaging', email: 'email', mail: 'email', password: 'passwords security', safe: 'security privacy', secure: 'security', private: 'privacy', hide: 'privacy', vpn: 'vpn network', backup: 'backup sync', cloud: 'cloud storage', file: 'files', money: 'budget finance', budget: 'budget finance', bill: 'invoices', invoice: 'invoices', company: 'business', startup: 'business', game: 'gamedev games', games: 'gamedev', '3d': '3d modeling', animate: 'animation', animation: 'animation', ai: 'ai', gpt: 'ai llm', chatbot: 'ai chat', local: 'offline open-source', offline: 'offline', free: 'free open-source', cheap: 'free', open: 'open-source', collaborate: 'collaboration teams', together: 'collaboration', team: 'teams', project: 'projects', kanban: 'kanban boards', spreadsheet: 'spreadsheet', excel: 'spreadsheet', data: 'data analytics', chart: 'charts analytics', database: 'database', sql: 'sql database', notes: 'notes', note: 'notes', diary: 'journal', journal: 'journal', learn: 'learning', language: 'language learning', flashcard: 'flashcards', server: 'self-host servers', host: 'hosting', deploy: 'deploy hosting', terminal: 'terminal command-line', browser: 'browser', ads: 'adblock', smart: 'smart-home', home: 'smart-home', automate: 'automation', automation: 'automation workflows', shortcut: 'shortcuts', edit: 'editing', record: 'recording', screen: 'screen-capture', design: 'design', logo: 'logo vector', icon: 'icons vector', poster: 'posters templates', slide: 'slides', presentation: 'slides' };
  function stem(w) { return w.replace(/(ing|ers|er|ed|es|s)$/, function (m, s, off, str) { return str.length - m.length >= 3 ? '' : m; }); }
  function tokens(text) { return (String(text).toLowerCase().match(/[a-z0-9+#-]+/g) || []).filter(function (w) { return STOP.indexOf(w) < 0 && w.length > 1; }); }
  function expand(ws) { var main = {}, extra = {}; ws.forEach(function (w) { main[stem(w)] = 1; (SYN[w] || '').split(' ').forEach(function (s) { if (s && !main[stem(s)]) extra[stem(s)] = 1; }); }); return { main: Object.keys(main), extra: Object.keys(extra).filter(function (k) { return !main[k]; }) }; }
  function score(p, ex, catOnly) {
    var s = 0, why = [], name = p.name.toLowerCase(), cat = p.cat.toLowerCase(), desc = p.desc.toLowerCase(), tags = p.tags.map(stem);
    function one(t, wgt, isMain) {
      var hit = 0;
      if (name === t || stem(name) === t) { hit += 6; } else if (name.indexOf(t) >= 0) hit += 4;
      if (tags.indexOf(t) >= 0) { hit += 3; var orig = p.tags[tags.indexOf(t)]; if (why.indexOf(orig) < 0) why.push(orig); }
      else if (t.length > 3 && tags.some(function (g) { return g.indexOf(t) === 0 || t.indexOf(g) === 0 && g.length > 3; })) { hit += 1.6; }
      if (cat.indexOf(t) >= 0) hit += 2.5;
      if (desc.indexOf(t) >= 0) hit += 1.4;
      s += hit * wgt;
    }
    ex.main.forEach(function (t) { one(t, 1, true); }); ex.extra.forEach(function (t) { one(t, .55, false); });
    if (catOnly && p.cat === catOnly) s += 20;
    return { s: s, why: why };
  }
  function passes(p) {
    if (state.plat.length && !state.plat.some(function (k) { return p.plat.indexOf(k) >= 0; })) return false;
    if (state.free && p.price !== 'free' && p.price !== 'oss') return false;
    if (p.level > state.level) return false;
    if (state.who === 'solo' && p.who === 'team') return false;
    if (state.who === 'team' && p.who === 'solo') return false;
    return true;
  }
  function recommend(text, cat) {
    var ex = expand(tokens(text)), n = ex.main.length, out = [];
    D.forEach(function (p) {
      if (!passes(p)) return;
      var r = score(p, ex, cat);
      if (n || cat) { if (r.s <= 0) return; } else if (!(state.plat.length || state.free || state.level < 3 || state.who !== 'any')) return;
      var best = n ? n * 5.5 : 20, ratio = Math.min(1, r.s / best);
      // words about who it is for nudge the order: a team asks for team tools, "just me" for personal ones
      if (/\b(team|teams|colleagues|coworkers|company|staff|together|group)\b/i.test(text) && p.who === 'solo') r.s *= .6;
      if (/\b(personal|myself|just me|alone|solo|my own)\b/i.test(text) && p.who === 'team') r.s *= .6;
      var pct = Math.round(38 + 61 * Math.pow(ratio, .75));
      out.push({ p: p, pct: n || cat ? pct : 70, why: r.why, s: r.s });
    });
    out.sort(function (a, b) { return b.s - a.s || (a.p.price === 'paid') - (b.p.price === 'paid') || a.p.name.localeCompare(b.p.name); });
    return out.slice(0, 12);
  }
  function reasons(r) {
    var w = r.why.filter(function (t) { return t !== 'free' && t !== 'open-source'; }).slice(0, 4).map(function (t) { return 'Good for ' + t.replace(/-/g, ' '); });
    var bits = [];
    if (state.plat.length) bits.push('Works on ' + state.plat.filter(function (k) { return r.p.plat.indexOf(k) >= 0; }).map(function (k) { return PLAT[k]; }).join(', '));
    if (state.free && (r.p.price === 'free' || r.p.price === 'oss')) bits.push('Free to use');
    if (state.level < 3 || r.p.level === 1) bits.push(LEVEL[r.p.level]);
    if (r.p.price === 'oss') bits.push('Open source');
    return w.concat(bits).filter(function (x, i, a) { return a.indexOf(x) === i; }).slice(0, 5);
  }

  // ---- drawing
  function el(tag, cls, text) { var e = document.createElement(tag); if (cls) e.className = cls; if (text != null) e.textContent = text; return e; }
  var ICON = { save: '<svg viewBox="0 0 24 24"><path d="M6 4h12v17l-6-4-6 4z"/></svg>', out: '<svg viewBox="0 0 24 24"><path d="M14 4h6v6M20 4l-9 9M18 14v5H5V6h5"/></svg>', cmp: '<svg viewBox="0 0 24 24"><path d="M4 7h10M4 17h10M17 4l3 3-3 3M7 14l-3 3 3 3"/></svg>' };
  // badges come straight from what the catalog knows about a product
  function badges(p, first) {
    var b = []; if (first) b.push([first, '#ffd60a']);
    b.push(p.price === 'oss' ? ['Open source', '#30d158'] : p.price === 'free' ? ['Free', '#30d158'] : p.price === 'freemium' ? ['Free to start', '#22d3ee'] : ['Paid', '#ff8a1f']);
    if (p.level === 1) b.push(['Easy', '#3b82f6']); if (p.level === 3) b.push(['Pro', '#a855f7']);
    if (p.who === 'team') b.push(['Team', '#e81ce8']);
    if (p.plat.length >= 5) b.push(['Everywhere', '#ff2e93']);
    if (p.tags.indexOf('offline') >= 0) b.push(['Offline', '#ff3b4e']);
    if (p.tags.indexOf('privacy') >= 0) b.push(['Private', '#ff8a1f']);
    return b.slice(0, 5);
  }
  function badgeRow(p, first) { var r = el('div', 'badges'); badges(p, first).forEach(function (x) { var s = el('span', 'badge'); s.style.setProperty('--b', x[1]); s.appendChild(el('i')); s.appendChild(document.createTextNode(x[0])); r.appendChild(s); }); return r; }
  function actions(p) {
    var a = el('div', 'acts'), go = el('a', 'btn go'); go.href = p.url; go.target = '_blank'; go.rel = 'noopener noreferrer'; go.innerHTML = 'Visit ' + ICON.out; a.appendChild(go);
    var on0 = state.saved.indexOf(p.id) >= 0, sv = el('button', 'btn' + (on0 ? ' on' : '')); sv.type = 'button'; sv.innerHTML = ICON.save + '<span>' + (on0 ? 'Saved' : 'Save') + '</span>';
    sv.onclick = function () { toggleSave(p.id); var on = state.saved.indexOf(p.id) >= 0; sv.classList.toggle('on', on); sv.querySelector('span').textContent = on ? 'Saved' : 'Save'; };
    a.appendChild(sv); return a;
  }
  function ringEl(pct) { var ring = el('div', 'ring'); ring.innerHTML = '<svg viewBox="0 0 54 54"><circle class="bg" cx="27" cy="27" r="24" /><circle class="fg" cx="27" cy="27" r="24" style="--off:' + (150.8 * (1 - pct / 100)).toFixed(1) + '"/></svg>'; ring.appendChild(el('b', '', pct + '%')); ring.title = pct + '% match'; return ring; }
  function card(r, i) {
    var p = r.p, lead = i === 0, c = el('article', 'card' + (lead ? ' lead' : '')); c.style.setProperty('--i', i); c.style.setProperty('--c', catColor(p.cat));
    var head = el('div', 'chead'), t = el('div', 'ct'); t.appendChild(el('div', 'cat', p.cat)); t.appendChild(el(lead ? 'h2' : 'h3', '', p.name)); head.appendChild(t); head.appendChild(ringEl(r.pct));
    c.appendChild(head); c.appendChild(badgeRow(p, lead ? 'Best match' : (r.pct >= 85 ? 'Top pick' : '')));
    c.appendChild(el('p', 'desc', p.desc));
    var why = el('div', 'why'); reasons(r).forEach(function (x) { why.appendChild(el('span', '', x)); }); if (why.children.length) c.appendChild(why);
    var m = el('div', 'meta'); m.appendChild(el('span', '', p.plat.map(function (k) { return PLAT[k]; }).join(' · '))); c.appendChild(m);
    c.appendChild(actions(p)); return c;
  }
  // the front page: a lead story, a few more picks and one block for every topic
  function front() {
    var box = $('front'); box.textContent = ''; var d = new Date(), seed = d.getFullYear() * 372 + d.getMonth() * 31 + d.getDate();
    var pick = function (k) { return D[(seed * 7919 + k * 37) % D.length]; };
    var top = el('div', 'top-story'), lp = pick(0), lead = el('article', 'card lead story'); lead.style.setProperty('--c', catColor(lp.cat));
    lead.appendChild(el('div', 'cat', 'Pick of the day · ' + lp.cat)); lead.appendChild(el('h2', '', lp.name)); lead.appendChild(badgeRow(lp)); lead.appendChild(el('p', 'desc', lp.desc));
    var m = el('div', 'meta'); m.appendChild(el('span', '', lp.plat.map(function (k) { return PLAT[k]; }).join(' · '))); lead.appendChild(m); lead.appendChild(actions(lp)); top.appendChild(lead);
    var side = el('div', 'side'); side.appendChild(el('h4', '', 'Also worth a look'));
    var seen = {}; seen[lp.id] = 1; for (var k = 1, n = 0; n < 4 && k < 40; k++) { var q = pick(k); if (seen[q.id]) continue; seen[q.id] = 1; n++; var row = el('a', 'srow2'); row.href = q.url; row.target = '_blank'; row.rel = 'noopener noreferrer'; row.style.setProperty('--c', catColor(q.cat)); row.appendChild(el('span', 'k', q.cat)); row.appendChild(el('b', '', q.name)); row.appendChild(el('small', '', q.desc)); row.appendChild(badgeRow(q)); side.appendChild(row); }
    top.appendChild(side); box.appendChild(top);
    var cols = el('div', 'cols');
    cats.forEach(function (c) {
      var list = D.filter(function (p) { return p.cat === c; }), s = seed % list.length, sec = el('section', 'col'); sec.style.setProperty('--c', catColor(c));
      var hd = el('button', 'colh'); hd.type = 'button'; hd.appendChild(el('span', '', c)); hd.appendChild(el('em', '', list.length + ' picks →')); hd.onclick = function () { run('', c); }; sec.appendChild(hd);
      for (var i = 0; i < 3 && i < list.length; i++) { var p = list[(s + i) % list.length], it = el('a', 'item'); it.href = p.url; it.target = '_blank'; it.rel = 'noopener noreferrer'; it.appendChild(el('b', '', p.name)); it.appendChild(el('small', '', p.desc)); it.appendChild(badgeRow(p)); sec.appendChild(it); }
      cols.appendChild(sec);
    });
    box.appendChild(cols);
  }
  var last = { text: '', cat: '' };
  function run(text, cat) {
    last = { text: text, cat: cat || '' };
    var res = recommend(text, cat), box = $('results'), grid = $('grid'); grid.textContent = ''; box.hidden = false; $('front').hidden = true;
    $('rtitle').textContent = res.length ? (cat ? cat : 'Software that fits') : 'Nothing fits that yet';
    $('rsub').textContent = res.length ? res.length + ' pick' + (res.length === 1 ? '' : 's') + (text ? ' for “' + text.slice(0, 80) + (text.length > 80 ? '…' : '') + '”' : '') + ', best match first.' : 'Try other words, or loosen a filter above.';
    if (!res.length) grid.appendChild(el('div', 'empty', 'No software matched. Try describing the job in a few simple words, like “edit photos” or “manage tasks for a team”.'));
    res.forEach(function (r, i) { grid.appendChild(card(r, i)); });
    box.scrollIntoView({ behavior: matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth', block: 'start' });
  }
  $('backBtn').onclick = function () { $('results').hidden = true; $('front').hidden = false; last = { text: '', cat: '' }; $('q').value = ''; window.scrollTo({ top: 0, behavior: 'smooth' }); };
  $('ask').addEventListener('submit', function (e) { e.preventDefault(); run($('q').value.trim(), ''); });
  $('q').addEventListener('keydown', function (e) { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); $('ask').requestSubmit(); } });

  // ---- saved + compare
  function toggleSave(id) { var i = state.saved.indexOf(id); if (i < 0) state.saved.push(id); else state.saved.splice(i, 1); store.set('saved', state.saved); counts(); if (!$('drawer').hidden) drawSaved(); }
  function counts() { $('savedCount').textContent = state.saved.length; }
  function drawSaved() {
    var l = $('savedList'); l.textContent = '';
    if (!state.saved.length) l.appendChild(el('div', 'empty', 'Nothing saved yet. Press Save on a pick to keep it here!'));
    state.saved.forEach(function (id) { var p = D[id], r = el('div', 'srow'), d = el('div'); d.appendChild(el('b', '', p.name)); d.appendChild(el('small', '', p.cat + ' · ' + PRICE[p.price])); r.appendChild(d);
      var go = el('a', 'btn'); go.href = p.url; go.target = '_blank'; go.rel = 'noopener noreferrer'; go.innerHTML = ICON.out; go.title = 'Visit'; r.appendChild(go);
      var rm = el('button', 'btn'); rm.type = 'button'; rm.textContent = 'Remove'; rm.onclick = function () { toggleSave(id); }; r.appendChild(rm); l.appendChild(r); });
    $('compareBtn').style.display = state.saved.length > 1 ? '' : 'none';
  }
  $('savedBtn').onclick = function () { $('drawer').hidden = false; drawSaved(); };
  $('drawerX').onclick = function () { $('drawer').hidden = true; if (last.text || last.cat) run(last.text, last.cat); };
  $('compareBtn').onclick = function () {
    var ps = state.saved.slice(-4).map(function (i) { return D[i]; }), b = $('modalBody'); b.textContent = '';
    b.appendChild(el('h2', '', 'Side by side')); var t = el('table', 'cmp'), h = el('tr'); h.appendChild(el('th')); ps.forEach(function (p) { h.appendChild(el('th', '', p.name)); }); var th = el('thead'); th.appendChild(h); t.appendChild(th);
    var rows = [['What it is', function (p) { return p.desc; }], ['Topic', function (p) { return p.cat; }], ['Price', function (p) { return PRICE[p.price]; }], ['Works on', function (p) { return p.plat.map(function (k) { return PLAT[k]; }).join(', '); }], ['Skill', function (p) { return LEVEL[p.level]; }], ['Best for', function (p) { return p.who === 'both' ? 'One person or a team' : p.who === 'solo' ? 'One person' : 'Teams'; }]], tb = el('tbody');
    rows.forEach(function (r) { var tr = el('tr'); tr.appendChild(el('th', '', r[0])); ps.forEach(function (p) { tr.appendChild(el('td', '', r[1](p))); }); tb.appendChild(tr); }); t.appendChild(tb); b.appendChild(t);
    if (state.saved.length > 4) b.appendChild(el('p', 'desc', 'Comparing your 4 newest saves.')); $('modal').hidden = false;
  };
  $('modalX').onclick = function () { $('modal').hidden = true; };
  $('modal').addEventListener('click', function (e) { if (e.target === $('modal')) $('modal').hidden = true; });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { $('modal').hidden = true; $('drawer').hidden = true; } });
  counts(); front();
  window.Prodly = { recommend: recommend, state: state, run: run };
})();
