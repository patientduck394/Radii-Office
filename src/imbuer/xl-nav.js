/* Imbuer, extras from the GitHub issues (part 5): the sheet browser with groups (#10) and a roomier sidebar (#17).
   s.group = a group name (use "Sales / 2026" for a sub-group), s.closed = the sheet is put away (its tab is hidden, its data stays). */
(function () {
  'use strict';
  const X = (window.ImbuerXL = window.ImbuerXL || {}), esc = escapeHtml;
  const store = { get: (k) => { try { return localStorage.getItem('imbuer-xl-' + k); } catch (e) { return null; } }, set: (k, v) => { try { localStorage.setItem('imbuer-xl-' + k, v); } catch (e) {} } };

  // ---------- tabs: closed sheets hide ----------
  const dst = window.drawSheetTabs;
  if (typeof dst === 'function') window.drawSheetTabs = function () {
    const o = dst.apply(this, arguments);
    document.querySelectorAll('#sheet-tabs .stab').forEach((b) => { const s = book.sheets[+b.dataset.i]; b.style.display = s && s.closed ? 'none' : ''; });
    return o;
  };
  const openOnes = () => book.sheets.map((s, i) => i).filter((i) => !book.sheets[i].closed);
  X.setClosed = (i, closed) => {
    const s = book.sheets[i]; if (!s) return;
    if (closed) { s.closed = true; if (i === book.active) { const o = openOnes()[0]; if (o !== undefined) switchSheet(o); } } else delete s.closed;
    persistSheets(); drawSheetTabs();
    if (!openOnes().length) setTimeout(() => X.browser(), 50);
  };
  // ---------- the browser ----------
  X.browser = async () => {
    const draw = (el, q) => {
      q = (q || '').toLowerCase(); const groups = new Map();
      book.sheets.forEach((s, i) => { if (q && !s.name.toLowerCase().includes(q) && !(s.group || '').toLowerCase().includes(q)) return; const g = s.group || ''; if (!groups.has(g)) groups.set(g, []); groups.get(g).push(i); });
      let h = ''; [...groups.keys()].sort((a, b) => a.localeCompare(b)).forEach((g) => {
        const depth = g ? g.split('/').length - 1 : 0;
        h += `<div class="sb-g" style="padding-left:${depth * 14}px">${g ? '📁 ' + esc(g) : 'No group'}</div>`;
        groups.get(g).forEach((i) => { const s = book.sheets[i]; const used = Object.keys(s.data).length; h += `<div class="sb-r${s.closed ? ' closed' : ''}" style="margin-left:${depth * 14 + 10}px"><button data-go="${i}">${esc(s.name)}</button><small>${used} cells</small><input class="sb-grp" data-grp="${i}" value="${esc(s.group || '')}" placeholder="group"><button data-tog="${i}">${s.closed ? 'Open' : 'Close'}</button></div>`; });
      });
      el.querySelector('.sb-list').innerHTML = h || '<p class="dlg-hint">No sheets match!</p>';
    };
    await openDialog({ title: 'Sheet Browser', width: 560, body: '<input class="dlg-input sb-q" placeholder="Search sheets and groups…" style="width:100%;margin-bottom:8px"><div class="sb-list"></div><p class="dlg-hint">Type a group name to file a sheet (use <b>Sales / 2026</b> for a sub-group). Closed sheets are put away: their tabs hide but nothing is lost.</p>', buttons: [{ label: 'New sheet', value: 'new' }, { label: 'Done', value: 'ok', primary: true }],
      onOpen: (el, done) => { draw(el, ''); el.querySelector('.sb-q').addEventListener('input', (e) => draw(el, e.target.value));
        el.addEventListener('click', (e) => { const t = e.target; if (t.dataset.tog != null) { X.setClosed(+t.dataset.tog, !book.sheets[+t.dataset.tog].closed); draw(el, el.querySelector('.sb-q').value); } else if (t.dataset.go != null) { const i = +t.dataset.go; delete book.sheets[i].closed; drawSheetTabs(); switchSheet(i); done('ok'); } });
        el.addEventListener('change', (e) => { const i = e.target.dataset && e.target.dataset.grp; if (i == null) return; book.sheets[+i].group = e.target.value.trim().replace(/\s*\/\s*/g, ' / '); persistSheets(); draw(el, el.querySelector('.sb-q').value); X.side(); }); } }).then((r) => { if (r.value === 'new') { const s = addSheet(); if (s) { X.side(); } } });
    X.side();
  };
  // ---------- sidebar: collapsible sections, sheets, tools and functions ----------
  const SEC = [];
  function ensureSections(nav) {
    nav.querySelectorAll('.side-label').forEach((l) => {
      if (l.dataset.xl) return; l.dataset.xl = 1; const key = 'sec-' + l.textContent.trim(), st = l.nextElementSibling; if (!st || !st.classList.contains('pad-stack')) return;
      l.classList.add('xl-fold'); const apply = (on) => { st.style.display = on ? 'none' : ''; l.classList.toggle('shut', on); };
      apply(store.get(key) === '1'); l.addEventListener('click', () => { const on = st.style.display !== 'none'; apply(on); store.set(key, on ? '1' : '0'); });
    });
  }
  X.side = () => {
    const nav = document.getElementById('classic-side'); if (!nav) return;
    ensureSections(nav);
    let box = document.getElementById('xl-side'); const foot = nav.querySelector('.side-foot');
    if (!box) { box = document.createElement('div'); box.id = 'xl-side'; nav.insertBefore(box, foot);
      box.innerHTML = `<div class="side-label xl-fold" data-k="data">Data</div><div class="pad-stack" data-s="data">
        <button class="pad-btn" data-x="dr">Data Range</button><button class="pad-btn" data-x="form">Form View</button><button class="pad-btn" data-x="sql">Query Window</button><button class="pad-btn" data-x="lists">Dropdown Lists</button><button class="pad-btn" data-x="react">React to Click</button></div>
        <div class="side-label xl-fold" data-k="sheets">Sheets <span class="xl-br" data-x="browser" title="Open the sheet browser">Browse</span></div><div class="pad-stack xl-sheets" data-s="sheets"></div>
        <div class="side-label xl-fold" data-k="funcs">Functions</div><div class="pad-stack" data-s="funcs"><input class="xl-fq" placeholder="Find a function…"><div class="xl-fl"></div></div>`;
      box.addEventListener('click', (e) => { const x = e.target.closest('[data-x]'), k = e.target.closest('.xl-fold'), g = e.target.closest('[data-go]');
        if (x) { const f = { dr: X.drDialog, form: X.form, sql: X.queryWindow, lists: X.listsDialog, react: X.reactDialog, browser: X.browser }[x.dataset.x]; f && f(); return; }
        if (g) { const i = +g.dataset.go; delete book.sheets[i].closed; drawSheetTabs(); switchSheet(i); X.side(); return; }
        if (k && k.dataset.k) { const st = box.querySelector(`[data-s="${k.dataset.k}"]`), on = st.style.display !== 'none'; st.style.display = on ? 'none' : ''; k.classList.toggle('shut', on); store.set('sec-' + k.dataset.k, on ? '1' : '0'); } });
      const fq = box.querySelector('.xl-fq'), fl = box.querySelector('.xl-fl');
      const fn = () => { const q = fq.value.toLowerCase(); fl.innerHTML = FormulaEngine.functionList().filter((f) => !q || f.name.toLowerCase().includes(q)).slice(0, 40).map((f) => `<button class="xl-fn" data-fn="${f.name}" title="${esc((f.sig || '') + ' ' + (f.desc || ''))}">${f.name}</button>`).join(''); };
      fq.addEventListener('input', fn); fn();
      fl.addEventListener('mousedown', (e) => e.preventDefault()); fl.addEventListener('click', (e) => { const b = e.target.closest('[data-fn]'); if (b) insertFunctionName(b.dataset.fn); });
      ['data', 'sheets', 'funcs'].forEach((k) => { if (store.get('sec-' + k) === '1') { box.querySelector(`[data-s="${k}"]`).style.display = 'none'; box.querySelector(`[data-k="${k}"]`).classList.add('shut'); } });
    }
    const list = box.querySelector('.xl-sheets'); let h = '', last = null;
    const idx = book.sheets.map((s, i) => i).sort((a, b) => ((book.sheets[a].group || '').localeCompare(book.sheets[b].group || '')) || a - b);
    idx.forEach((i) => { const s = book.sheets[i]; if (s.closed) return; if ((s.group || '') !== last) { last = s.group || ''; if (last) h += `<div class="xl-sg">${esc(last)}</div>`; } h += `<button class="pad-btn${i === book.active ? ' xl-on' : ''}" data-go="${i}">${esc(s.name)}</button>`; });
    list.innerHTML = h;
  };
  const sw = window.switchSheet; if (typeof sw === 'function') window.switchSheet = function () { const o = sw.apply(this, arguments); try { X.side(); } catch (e) {} return o; };
  setTimeout(() => { try { X.side(); drawSheetTabs(); if (!openOnes().length) X.browser(); } catch (e) {} }, 700);
})();
// a Browse button next to the sheet tabs, so the browser works in every layout
(function () {
  function add() { const tabs = document.getElementById('sheet-tabs'); if (!tabs || document.getElementById('xl-browse')) return; const b = document.createElement('button'); b.id = 'xl-browse'; b.type = 'button'; b.title = 'Sheet browser: groups, open and close sheets'; b.innerHTML = '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/></svg>'; b.addEventListener('click', () => window.ImbuerXL.browser()); tabs.parentNode.insertBefore(b, tabs); }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', add); else add();
  setTimeout(add, 900);
})();
