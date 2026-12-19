/* Prodly: describe what you want to do, get software that fits, with the reasons. Uncopyright (public domain). */
(function () {
  'use strict';
  var D = window.PRODLY_DATA, $ = function (id) { return document.getElementById(id); };
  var COLORS = [['red', '#ff3b4e'], ['orange', '#ff8a1f'], ['yellow', '#ffd60a'], ['green', '#30d158'], ['cyan', '#22d3ee'], ['blue', '#3b82f6'], ['purple', '#a855f7'], ['magenta', '#e81ce8'], ['fuchsia', '#ff2e93']];
  var PLAT = { web: 'In the browser', win: 'Windows', mac: 'Mac', linux: 'Linux', ios: 'iPhone and iPad', android: 'Android' };
  var PRICE = { free: 'Free', oss: 'Free and open source', freemium: 'Free to start', paid: 'Paid', unknown: 'Check the maker\'s site' };
  var API = (/^(localhost|127\.0\.0\.1)$/.test(location.hostname) && /[?&]api=/.test(location.search)) ? decodeURIComponent(location.search.split('api=')[1].split('&')[0]) : 'https://prodly.radii-office.com';
  var byId = {}; D.forEach(function (p) { byId[p.id] = p; });
  var LEVEL = { 1: 'Easy to pick up', 2: 'Takes a little learning', 3: 'For experienced people' };
  var store = { get: function (k, d) { try { var v = localStorage.getItem('prodly_' + k); return v == null ? d : JSON.parse(v); } catch (e) { return d; } }, set: function (k, v) { try { localStorage.setItem('prodly_' + k, JSON.stringify(v)); } catch (e) { /* private mode */ } } };
  var state = { plat: [], free: false, level: 3, who: 'any', from: 'any', saved: store.get('saved', []) };

  // ---- look: cyan is the main color. Other colors show up in badges, topic names and small details.
  var TOPICS = window.PRODLY_TOPICS, cats = [];
  function hue(i) { return COLORS[((i % 9) + 9) % 9][1]; }
  function catColor(c) { var i = TOPICS.indexOf(c); return [ '#ff8a1f', '#3b82f6', '#ff2e93', '#30d158', '#a855f7', '#ffd60a', '#ff3b4e' ][i < 0 ? 6 : i % 7]; }
  function topics() { cats = TOPICS.filter(function (t) { return D.some(function (p) { return p.cat === t; }); }); }
  topics();
  (function () { var d = new Date(); $('date').textContent = d.toLocaleDateString(undefined, { weekday: 'long', month: 'long', day: 'numeric' }); })();
  var BL = document.querySelectorAll('.blobs i'); ['#22d3ee', '#0891b2', '#67e8f9', '#0ea5e9', '#22d3ee', '#14b8a6', '#0891b2', '#a855f7', '#22d3ee'].forEach(function (c, i) { if (BL[i]) BL[i].style.background = c; });
  // the topic strip under the masthead
  function nav() { var n = $('sections'); n.textContent = ''; cats.forEach(function (c) { var b = document.createElement('button'); b.type = 'button'; b.className = 'sec'; b.style.setProperty('--c', catColor(c)); b.innerHTML = '<i></i>'; b.appendChild(document.createTextNode(c)); b.onclick = function () { run('', c); }; n.appendChild(b); }); }
  nav();

  // the button fills from the pointer
  document.addEventListener('pointermove', function (e) { var b = e.target.closest && e.target.closest('.liquid-btn'); if (!b) return; var r = b.getBoundingClientRect(); b.style.setProperty('--x', (e.clientX - r.left) + 'px'); b.style.setProperty('--y', (e.clientY - r.top) + 'px'); });

  // the changing word in the heading
  var words = ['get done', 'build', 'write', 'organize', 'design', 'learn', 'record', 'protect', 'automate', 'share'], wi = 0;
  setInterval(function () { var f = $('flow'); if (document.activeElement === $('q') && $('q').value) return; f.classList.add('out'); setTimeout(function () { wi = (wi + 1) % words.length; f.textContent = words[wi]; f.classList.remove('out'); }, 420); }, 2800);

  // ---- filters
  function chip(label, on, fn) { var b = document.createElement('button'); b.type = 'button'; b.className = 'chip'; b.textContent = label; b.setAttribute('aria-pressed', String(!!on)); b.onclick = function () { fn(b); }; return b; }
  function group(title) { var g = document.createElement('div'); g.className = 'fgroup'; var s = document.createElement('span'); s.textContent = title; g.appendChild(s); $('filters').appendChild(g); return g; }
  (function buildFilters() {
    var f = group('From'), fv = [['any', 'Everyone'], ['radii', 'Radii Office'], ['user', 'Community']], fb = [];
    fv.forEach(function (x) { var c = chip(x[1], x[0] === 'any', function () { state.from = x[0]; fb.forEach(function (q, j) { q.setAttribute('aria-pressed', String(fv[j][0] === x[0])); }); }); fb.push(c); f.appendChild(c); });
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
    if (state.from !== 'any' && p.by !== state.from) return false;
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
      if (n || cat) { if (r.s <= 0) return; } else if (!(state.plat.length || state.free || state.level < 3 || state.who !== 'any' || state.from !== 'any')) return;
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
    var b = [], t = p.tags;
    if (first) b.push([first, '#ffd60a']);
    b.push(p.by === 'user' ? ['Community', '#ff8a1f'] : ['Radii Office', '#22d3ee']);
    if (p.by !== 'user') b.push(['Free', '#30d158']);
    if (p.level === 1 && p.by !== 'user') b.push(['Easy', '#3b82f6']); if (p.level === 3) b.push(['Pro', '#ff8a1f']);
    if (p.who === 'team' && p.by !== 'user') b.push(['Team', '#ff3b4e']);
    if (t.indexOf('collaboration') >= 0 || t.indexOf('live') >= 0) b.push(['Live together', '#ff2e93']);
    if (t.indexOf('keydown') >= 0) b.push(['Keydown', '#a855f7']);
    if (t.indexOf('ai') >= 0) b.push(['AI', '#e81ce8']);
    if (t.indexOf('games') >= 0) b.push(['Play', '#ffd60a']);
    return b.slice(0, 5);
  }
  function badgeRow(p, first) { var r = el('div', 'badges'); badges(p, first).forEach(function (x) { var s = el('span', 'badge'); s.style.setProperty('--b', x[1]); s.appendChild(el('i')); s.appendChild(document.createTextNode(x[0])); r.appendChild(s); }); return r; }
  function actions(p) {
    var a = el('div', 'acts'), go = el('a', 'btn go'); go.href = p.url; go.target = p.by === 'user' ? '_blank' : '_self'; go.rel = 'noopener noreferrer'; go.innerHTML = (p.by === 'user' ? 'Visit' : 'Open') + ' ' + ICON.out; a.appendChild(go);
    var on0 = state.saved.indexOf(p.id) >= 0, sv = el('button', 'btn' + (on0 ? ' on' : '')); sv.type = 'button'; sv.innerHTML = ICON.save + '<span>' + (on0 ? 'Saved' : 'Save') + '</span>';
    sv.onclick = function () { toggleSave(p.id); var on = state.saved.indexOf(p.id) >= 0; sv.classList.toggle('on', on); sv.querySelector('span').textContent = on ? 'Saved' : 'Save'; };
    a.appendChild(sv);
    if (p.by === 'user') { var rp = el('button', 'btn rep'); rp.type = 'button'; rp.textContent = 'Report'; rp.title = 'Report this product if it is spam or does not belong here'; rp.onclick = function () { report(p, rp); }; a.appendChild(rp); }
    return a;
  }
  function ringEl(pct) { var ring = el('div', 'ring'); ring.innerHTML = '<svg viewBox="0 0 54 54"><circle class="bg" cx="27" cy="27" r="24" /><circle class="fg" cx="27" cy="27" r="24" style="--off:' + (150.8 * (1 - pct / 100)).toFixed(1) + '"/></svg>'; ring.appendChild(el('b', '', pct + '%')); ring.title = pct + '% match'; return ring; }
  function card(r, i, small) {
    var p = r.p, lead = i === 0, c = el('article', 'card' + (lead ? ' lead' : '')); c.style.setProperty('--i', i); c.style.setProperty('--c', catColor(p.cat));
    var head = el('div', 'chead'), t = el('div', 'ct'); t.appendChild(el('div', 'cat', p.cat)); t.appendChild(el(lead ? 'h2' : 'h3', '', p.name)); head.appendChild(t); if (r.pct) head.appendChild(ringEl(r.pct));
    c.appendChild(head); c.appendChild(badgeRow(p, r.pct ? (lead ? 'Best match' : (r.pct >= 85 ? 'Top pick' : '')) : ''));
    c.appendChild(el('p', 'desc', p.desc));
    var why = el('div', 'why'); reasons(r).forEach(function (x) { why.appendChild(el('span', '', x)); }); if (why.children.length) c.appendChild(why);
    var m = el('div', 'meta'); m.appendChild(el('span', '', p.by === 'user' ? 'Shared by the community. Check the site before you use it.' : 'Made by Radii Office · runs in your browser')); c.appendChild(m);
    c.appendChild(actions(p)); return c;
  }
  // the front page: a lead story, a few more picks and one block for every topic
  function front() {
    var box = $('front'); box.textContent = ''; var d = new Date(), seed = d.getFullYear() * 372 + d.getMonth() * 31 + d.getDate();
    var OFF = D.filter(function (p) { return p.by === 'radii' && p.name !== 'Prodly'; }), pick = function (k) { return OFF[(seed * 7919 + k * 37) % OFF.length]; };
    var top = el('div', 'top-story'), lp = pick(0), lead = el('article', 'card lead story'); lead.style.setProperty('--c', catColor(lp.cat));
    lead.appendChild(el('div', 'cat', 'Pick of the day · ' + lp.cat)); lead.appendChild(el('h2', '', lp.name)); lead.appendChild(badgeRow(lp)); lead.appendChild(el('p', 'desc', lp.desc));
    var m = el('div', 'meta'); m.appendChild(el('span', '', 'Made by Radii Office · runs in your browser')); lead.appendChild(m); lead.appendChild(actions(lp)); top.appendChild(lead);
    var side = el('div', 'side'); side.appendChild(el('h4', '', 'Also worth a look'));
    var seen = {}; seen[lp.id] = 1; for (var k = 1, n = 0; n < 4 && k < 40; k++) { var q = pick(k); if (seen[q.id]) continue; seen[q.id] = 1; n++; var row = el('a', 'srow2'); row.href = q.url; row.target = '_blank'; row.rel = 'noopener noreferrer'; row.style.setProperty('--c', catColor(q.cat)); row.appendChild(el('span', 'k', q.cat)); row.appendChild(el('b', '', q.name)); row.appendChild(el('small', '', q.desc)); row.appendChild(badgeRow(q)); side.appendChild(row); }
    top.appendChild(side); box.appendChild(top);
    var cols = el('div', 'cols');
    cats.forEach(function (c) {
      var all = D.filter(function (p) { return p.cat === c; }), off = all.filter(function (p) { return p.by === 'radii'; }), com = all.filter(function (p) { return p.by === 'user'; }), sec = el('section', 'col'); sec.style.setProperty('--c', catColor(c));
      var show = [], s = off.length ? seed % off.length : 0, want = com.length ? 2 : 3;
      for (var i = 0; i < want && i < off.length; i++) show.push(off[(s + i) % off.length]);
      if (com.length) show.push(com[0]);
      var hd = el('button', 'colh'); hd.type = 'button'; hd.appendChild(el('span', '', c)); hd.appendChild(el('em', '', all.length + ' pick' + (all.length === 1 ? '' : 's') + ' →')); hd.onclick = function () { run('', c); }; sec.appendChild(hd);
      show.forEach(function (p) { var it = el('a', 'item'); it.href = p.url; if (p.by === 'user') { it.target = '_blank'; it.rel = 'noopener noreferrer'; } it.appendChild(el('b', '', p.name)); it.appendChild(el('small', '', p.desc)); it.appendChild(badgeRow(p)); sec.appendChild(it); });
      cols.appendChild(sec);
    });
    box.appendChild(cols);
    // the community corner
    var cm = el('section', 'community'), ch = el('div', 'cmhead'), fresh = D.filter(function (p) { return p.by === 'user'; });
    var ct = el('div'); ct.appendChild(el('h3', '', 'Fresh from the community')); ct.appendChild(el('p', '', 'Software that people like you shared. Made something, or found something great?')); ch.appendChild(ct);
    var sb = el('button', 'liquid-btn small submit'); sb.type = 'button'; sb.appendChild(el('span', '', 'Submit a product')); sb.onclick = submitForm; ch.appendChild(sb); cm.appendChild(ch);
    var cg = el('div', 'cmgrid'); fresh.slice(0, 6).forEach(function (p, i) { cg.appendChild(card({ p: p, pct: 0, why: [] }, i + 1, true)); }); if (!fresh.length) cg.appendChild(el('div', 'empty', 'Nothing here yet. Be the first to submit a product!')); cm.appendChild(cg); box.appendChild(cm);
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
  function savedNow() { return state.saved.filter(function (id) { return byId[id]; }); }
  function counts() { $('savedCount').textContent = savedNow().length; }
  function drawSaved() {
    var l = $('savedList'); l.textContent = '';
    if (!savedNow().length) l.appendChild(el('div', 'empty', 'Nothing saved yet. Press Save on a pick to keep it here!'));
    state.saved.filter(function (id) { return byId[id]; }).forEach(function (id) { var p = byId[id], r = el('div', 'srow'), d = el('div'); d.appendChild(el('b', '', p.name)); d.appendChild(el('small', '', p.cat + ' · ' + (p.by === 'user' ? 'Community' : 'Radii Office'))); r.appendChild(d);
      var go = el('a', 'btn'); go.href = p.url; go.target = '_blank'; go.rel = 'noopener noreferrer'; go.innerHTML = ICON.out; go.title = 'Visit'; r.appendChild(go);
      var rm = el('button', 'btn'); rm.type = 'button'; rm.textContent = 'Remove'; rm.onclick = function () { toggleSave(id); }; r.appendChild(rm); l.appendChild(r); });
    $('compareBtn').style.display = savedNow().length > 1 ? '' : 'none';
  }
  $('savedBtn').onclick = function () { $('drawer').hidden = false; drawSaved(); };
  $('drawerX').onclick = function () { $('drawer').hidden = true; if (last.text || last.cat) run(last.text, last.cat); };
  $('compareBtn').onclick = function () {
    var ps = savedNow().slice(-4).map(function (i) { return byId[i]; }), b = $('modalBody'); b.textContent = '';
    b.appendChild(el('h2', '', 'Side by side')); var t = el('table', 'cmp'), h = el('tr'); h.appendChild(el('th')); ps.forEach(function (p) { h.appendChild(el('th', '', p.name)); }); var th = el('thead'); th.appendChild(h); t.appendChild(th);
    var rows = [['What it is', function (p) { return p.desc; }], ['Topic', function (p) { return p.cat; }], ['From', function (p) { return p.by === 'user' ? 'The community' : 'Radii Office'; }], ['Skill', function (p) { return p.by === 'user' ? 'Check the maker\'s site' : LEVEL[p.level]; }], ['Best for', function (p) { return p.by === 'user' ? 'Check the maker\'s site' : p.who === 'both' ? 'One person or a team' : p.who === 'solo' ? 'One person' : 'Teams'; }]], tb = el('tbody');
    rows.forEach(function (r) { var tr = el('tr'); tr.appendChild(el('th', '', r[0])); ps.forEach(function (p) { tr.appendChild(el('td', '', r[1](p))); }); tb.appendChild(tr); }); t.appendChild(tb); b.appendChild(t);
    if (savedNow().length > 4) b.appendChild(el('p', 'desc', 'Comparing your 4 newest saves.')); $('modal').hidden = false;
  };
  $('modalX').onclick = function () { $('modal').hidden = true; };
  $('modal').addEventListener('click', function (e) { if (e.target === $('modal')) $('modal').hidden = true; });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { $('modal').hidden = true; $('drawer').hidden = true; } });
  // ---- the community: products people submit, kept by the Prodly server
  function addCommunity(it) {
    var words = {}, t = []; (it.name + ' ' + it.desc + ' ' + it.topic).toLowerCase().replace(/[^a-z0-9+#\- ]/g, ' ').split(/\s+/).forEach(function (w) { if (w.length > 2 && STOP.indexOf(w) < 0 && !words[w]) { words[w] = 1; t.push(w); } });
    var p = { id: 'u' + it.id, uid: it.id, name: it.name, cat: it.topic, desc: it.desc, tags: t, plat: [], price: 'unknown', url: it.url, level: 1, who: 'both', by: 'user' };
    if (byId[p.id]) return null; D.push(p); byId[p.id] = p; return p;
  }
  function loadCommunity() {
    fetch(API + '/api/products').then(function (r) { return r.ok ? r.json() : null; }).then(function (d) {
      if (!d || !d.items) return; d.items.slice().reverse().forEach(addCommunity);
      topics(); nav(); counts(); if (!$('results').hidden) run(last.text, last.cat); else front();
    }).catch(function () { /* the Radii Office products still work without it */ });
  }
  function toast(t) { var n = el('div', 'toast', t); document.body.appendChild(n); setTimeout(function () { n.classList.add('out'); setTimeout(function () { n.remove(); }, 400); }, 3200); }
  function report(p, btn) {
    if (!confirm('Report ' + p.name + '? Do this for spam or anything that is not real software.')) return;
    fetch(API + '/api/report', { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ id: p.uid }) }).then(function (r) { return r.json(); }).then(function (d) {
      if (d.error) { toast(d.error); return; } btn.disabled = true; btn.textContent = 'Reported'; toast('Thank you! We will look at it.');
    }).catch(function () { toast('That did not go through. Try again in a bit!'); });
  }
  function submitForm() {
    var b = $('modalBody'); b.textContent = ''; b.appendChild(el('h2', '', 'Submit a product'));
    b.appendChild(el('p', 'desc', 'Share software people can use. It shows up under Community right away. Spam and anything that is not software gets reported away!'));
    var f = el('form', 'subform'); f.autocomplete = 'off';
    function field(label, node) { var l = el('label'); l.appendChild(el('span', '', label)); l.appendChild(node); f.appendChild(l); return node; }
    var name = el('input'); name.maxLength = 40; name.required = true; name.placeholder = 'Product name'; field('Name', name);
    var topic = el('select'); TOPICS.forEach(function (t) { var o = el('option', '', t); o.value = t; topic.appendChild(o); }); field('Topic', topic);
    var desc = el('textarea'); desc.maxLength = 200; desc.rows = 3; desc.required = true; desc.placeholder = 'One sentence about what it does and who it is for'; field('What it does', desc);
    var url = el('input'); url.type = 'url'; url.required = true; url.placeholder = 'https://'; field('Link', url);
    var hp = el('input'); hp.name = 'website'; hp.tabIndex = -1; hp.className = 'hp'; hp.setAttribute('aria-hidden', 'true'); f.appendChild(hp);
    var err = el('p', 'err'); f.appendChild(err);
    var go = el('button', 'liquid-btn small'); go.type = 'submit'; go.appendChild(el('span', '', 'Submit')); f.appendChild(go);
    f.onsubmit = function (e) {
      e.preventDefault(); err.textContent = ''; go.disabled = true;
      fetch(API + '/api/submit', { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ name: name.value, topic: topic.value, desc: desc.value, url: url.value, website: hp.value }) }).then(function (r) { return r.json(); }).then(function (d) {
        go.disabled = false; if (d.error) { err.textContent = d.error; return; }
        $('modal').hidden = true; toast('Thank you! Your product is in Prodly.'); loadCommunity();
      }).catch(function () { go.disabled = false; err.textContent = 'That did not go through. Check your connection and try again!'; });
    };
    b.appendChild(f); $('modal').hidden = false; name.focus();
  }
  $('submitBtn').onclick = submitForm;
  counts(); front(); loadCommunity();
  window.Prodly = { recommend: recommend, state: state, run: run, reload: loadCommunity };
})();
