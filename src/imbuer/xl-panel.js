/* Imbuer, extras from the GitHub issues (part 7): the side panel (#17, #10, #19, #21, #20). It works in every layout.
   Formula: a roomy editor (Enter breaks the line, Alt+Enter submits), click a cell to put it in. Data: everything about the sheet's data range.
   Sheets: a small sheet manager with groups. Options: how Enter, references and undo behave. */
(function () {
  'use strict';
  const X = (window.ImbuerXL = window.ImbuerXL || {}), FE = window.FormulaEngine, L = (i) => FE.indexToCol(i), esc = escapeHtml;
  const TABS = [['formula', 'Formula'], ['data', 'Data'], ['sheets', 'Sheets'], ['options', 'Options']];
  const KEY = 'imbuer-xl-panel'; let el = null, body = null, tab = 'formula', open = false, openCol = null, view = 'group', draft = null;
  const keep = () => { try { localStorage.setItem(KEY, JSON.stringify({ tab, open, view })); } catch (e) { /* private mode */ } };
  const FOLDER = '<svg viewBox="0 0 24 24" width="13" height="13" fill="currentColor"><path d="M3 7a2 2 0 0 1 2-2h4.2c.5 0 1 .2 1.4.6L12 7h7a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/></svg>';

  function build() {
    el = document.createElement('aside'); el.id = 'xl-panel'; el.setAttribute('aria-label', 'Side panel');
    el.innerHTML = `<div class="xp-tabs" role="tablist">${TABS.map(([k, n]) => `<button type="button" role="tab" data-tab="${k}">${n}</button>`).join('')}<button type="button" class="xp-x" title="Close the side panel" aria-label="Close the side panel">×</button></div><div class="xp-body"></div>`;
    document.body.append(el); body = el.querySelector('.xp-body');
    el.addEventListener('click', onClick); el.addEventListener('change', onChange); el.addEventListener('contextmenu', onMenu); el.addEventListener('dblclick', (e) => { const g = e.target.closest('[data-go]'); if (g) rename(+g.dataset.go); });
    el.addEventListener('keydown', (e) => { if (e.key === 'Escape') { focusGrid(); } });
    const g = document.getElementById('grid-scroll'); new ResizeObserver(place).observe(g); addEventListener('resize', place);
  }
  function place() {
    if (!el || !open) return; const r = document.getElementById('grid-scroll').getBoundingClientRect();
    if (innerWidth < 760) { el.style.cssText = ''; return; }
    el.style.top = r.top + 'px'; el.style.height = r.height + 'px'; el.style.left = r.right + 8 + 'px';
  }
  X.panel = (t, col) => {
    if (!el) build(); if (t === undefined && open) { open = false; } else { open = true; if (t) tab = t; }
    if (col !== undefined) openCol = col; document.body.classList.toggle('xl-panel', open); document.getElementById('xl-side-btn')?.classList.toggle('on', open); keep(); draw(); requestAnimationFrame(() => { place(); dispatchEvent(new Event('resize')); });
  };
  X.panelDraw = () => { if (open && !(tab === 'formula' && draft)) draw(); };
  X.panelSel = () => { if (open && tab === 'formula' && !draft) formulaFill(); };
  function draw() {
    if (!el || !open) return; const top = body.scrollTop;
    el.querySelectorAll('[data-tab]').forEach((b) => { b.classList.toggle('on', b.dataset.tab === tab); b.setAttribute('aria-selected', b.dataset.tab === tab); });
    ({ formula: formulaTab, data: dataTab, sheets: sheetsTab, options: optionsTab })[tab](); body.scrollTop = top;
  }

  // ---------- Formula ----------
  const ta = () => body.querySelector('.xp-ta');
  function formulaFill() { const t = ta(); if (!t) return; const id = idOf(sel.act.r, sel.act.c), v = sh().data[id]; t.value = v === undefined ? '' : String(v); body.querySelector('.xp-cell').textContent = id; }
  function formulaTab() {
    draft = null;
    body.innerHTML = `<div class="xp-row"><b class="xp-cell"></b><span class="xp-hint">Enter breaks the line, Alt+Enter puts it in the cell</span></div><textarea class="xp-ta" rows="6" spellcheck="false" aria-label="Formula"></textarea>
      <div class="xp-row"><button type="button" class="dlg-btn primary" data-do="submit">Put in the cell</button><button type="button" class="dlg-btn" data-do="drop">Cancel</button></div>
      <div class="xp-seg" role="group" aria-label="References you click"><button type="button" data-ref="rel">Moving</button><button type="button" data-ref="fix">Fixed</button></div><p class="xp-hint">Click a cell while you write to put it in. Moving references follow when you copy the formula, fixed ones stay.</p>
      <details><summary>Ways to write it</summary><div class="xp-code">B(row) · the same row in column B<br>price(row) * 15% · a column by its name<br>sum(debit(first):debit(row)) · up to this row<br>sum(grades(row)) · a column group<br>staff.pay · a column on another sheet<br>C(E3) · the row number is in E3<br>=sum F5:F20 where any of A5:A20 = G(row)<br>=select B2:B9 where first of A2:A9 = D1<br>=if A1 > 5 then "yes" else "no"</div></details>
      <input class="dlg-input xp-fq" placeholder="Find a function…" aria-label="Find a function"><div class="xp-fl"></div>`;
    formulaFill(); seg(); fns('');
    const t = ta(); t.addEventListener('input', start); t.addEventListener('focus', start);
    t.addEventListener('keydown', (e) => { if (e.key === 'Enter' && (e.altKey || e.metaKey || e.ctrlKey)) { e.preventDefault(); submit(); } else if (e.key === 'Escape') { e.stopPropagation(); drop(); } else if (e.key === 'F4') { e.preventDefault(); refMode = refMode === 'fix' ? 'rel' : 'fix'; seg(); } });
    body.querySelector('.xp-fq').addEventListener('input', (e) => fns(e.target.value));
  }
  let refMode = 'rel'; const seg = () => body.querySelectorAll('[data-ref]').forEach((b) => b.classList.toggle('on', b.dataset.ref === refMode));
  const fns = (q) => { q = q.toLowerCase(); body.querySelector('.xp-fl').innerHTML = FE.functionList().filter((f) => !q || f.name.toLowerCase().includes(q) || (f.desc || '').toLowerCase().includes(q)).slice(0, 60).map((f) => `<button type="button" data-fn="${f.name}"><b>${f.name}</b><small>${esc(f.desc || '')}</small></button>`).join('') || '<p class="xp-hint">No function matches.</p>'; };
  const start = () => { if (!draft) draft = { r: sel.act.r, c: sel.act.c, s: sh().id, last: null }; };
  function drop() { draft = null; formulaFill(); focusGrid(); }
  function submit() {
    if (!draft) start(); const d = draft, k = book.sheets.findIndex((s) => s.id === d.s), v = ta().value.replace(/\s+$/, ''); draft = null; if (k < 0) return;
    if (book.active !== k) switchSheet(k); const s = sh(); change(() => { setRaw(s, d.r, d.c, v[0] === '=' ? closeParens(v) : v); autoFormat(s, d.r, d.c, v); }); if (prefs.enterMove === 'right') selectCell(d.r, d.c + 1); else selectCell(d.r + 1, d.c); formulaFill(); focusGrid();
  }
  function put(txt, a, b) { const t = ta(), i = a ?? t.selectionStart, j = b ?? t.selectionEnd; t.setRangeText(txt, i, j, 'end'); t.focus(); return [i, i + txt.length]; }
  function refText(r, c) {
    const s = sh(), pre = s.id === draft.s ? '' : (/^[A-Za-z_]\w*$/.test(s.name) ? s.name : "'" + s.name.replace(/'/g, "''") + "'") + '!';
    if (prefs.refStyle === 'brackets') { if (refMode === 'fix') return pre + L(c) + r; const k = r - draft.r; return (pre ? s.name.replace(/\s+/g, '_') + '.' : '') + L(c) + '(row' + (k > 0 ? '+' + k : k || '') + ')'; }
    return pre + (refMode === 'fix' ? '$' + L(c) + '$' + r : L(c) + r);
  }
  // clicking a cell while you write puts its reference in, Shift+click makes it a range
  document.addEventListener('mousedown', (e) => {
    if (!draft || !open || tab !== 'formula' || !ta()) return; const inGrid = e.target.closest && e.target.closest('#grid td'); if (!inGrid) return;
    const t = ta(), at = t.selectionStart, before = t.value.slice(0, at).replace(/\s+$/, ''), again = draft.last && draft.last.at[1] === at;
    if (t.value[0] !== '=' || !(again || /[=(,;+\-*/^&<>:]$/.test(before) || /\b(of|where|sum|average|max|min|from|select|if|then|else|and)$/i.test(before))) { draft = null; return; }
    e.preventDefault(); e.stopPropagation(); const r = +inGrid.dataset.r, c = +inGrid.dataset.c; let txt = refText(r, c);
    if (e.shiftKey && again) { txt = draft.last.txt + ':' + txt.replace(/^.*[!]/, ''); draft.last = { at: put(txt, draft.last.at[0], draft.last.at[1]), txt: draft.last.txt }; } else draft.last = { at: again ? put(txt, draft.last.at[0], draft.last.at[1]) : put(txt), txt };
  }, true);

  // ---------- Data ----------
  const sw = (k, on, label) => `<label class="xp-check"><input type="checkbox" data-set="${k}"${on ? ' checked' : ''}> ${label}</label>`;
  function dataTab() {
    const s = sh(), dr = s.dr;
    if (!dr) { body.innerHTML = `<h4>Data range</h4><p class="xp-hint">A sheet can have one data range: a header row with the rows under it. Its columns get names you can use in formulas, and you can sort, filter, brand and query it.</p><button type="button" class="dlg-btn primary" data-do="head">Use row ${sel.act.r} as the header</button>`; return; }
    const d = X.dr(s), b = dr.brand || {}, cols = []; for (let c = d.c0; c <= d.c1; c++) cols.push(c); const nm = (c) => String((dr.cols[c] || {}).name || s.data[L(c) + d.h] || L(c));
    const pick = (k, v, list) => `<select data-set="${k}">${list.map(([a, t]) => `<option value="${a}"${a === (v || '') ? ' selected' : ''}>${t}</option>`).join('')}</select>`;
    body.innerHTML = `<h4>Rows ${d.first} to ${d.last}, ${cols.length} column${cols.length === 1 ? '' : 's'}</h4>
      <div class="xp-two"><label>Header row<input type="number" min="1" data-set="h" value="${d.h}"></label><label>Footer row<input type="number" min="0" data-set="f" value="${d.f || ''}" placeholder="none"></label></div>
      ${sw('table', dr.table !== false, 'Color the header row')}${sw('plus', dr.plus !== false, 'Show a + under the last row')}
      <h4>Banding</h4><div class="xp-two"><label>Rows${pick('rows', b.rows, [['', 'None'], ['alt', 'Every other'], ['pick', 'Ones I pick']])}</label><label>Columns${pick('cols', b.cols, [['', 'None'], ['alt', 'Every other'], ['pick', 'Ones I pick']])}</label></div><label class="xp-check"><input type="color" data-set="color" value="${b.color || '#0ea5b7'}"> Color</label>
      ${b.rows === 'pick' ? '<button type="button" class="dlg-btn" data-do="brandrows">Brand the selected rows, on or off</button>' : ''}${b.cols === 'pick' ? '<p class="xp-hint">Tick “Brand” at a column below. New rows get it too.</p>' : ''}
      <h4>Columns</h4>${cols.map((c) => { const k = dr.cols[c] || {}; return `<details class="xp-col" data-c="${c}"${openCol === c ? ' open' : ''}><summary><b>${L(c)}</b> ${esc(nm(c))}${k.formula ? ' <i>formula</i>' : ''}${k.src ? ' <i>linked</i>' : ''}${k.unique ? ' <i>unique</i>' : ''}</summary>
        <label>Name<input data-col="name" value="${esc(k.name || '')}" placeholder="${esc(nm(c))}"></label><label>Type<select data-col="type">${['', 'text', 'number', 'date', 'yes/no'].map((t) => `<option value="${t}"${(k.type || '') === t ? ' selected' : ''}>${t || 'any'}</option>`).join('')}</select></label><label>Formula for every row<input data-col="formula" value="${esc(k.formula || '')}" placeholder="price(row) * amount(row)"></label><label>Takes its values from<input data-col="src" value="${esc(k.src || '')}" placeholder="sheet.column" list="xp-src"></label>
        <label class="xp-check"><input type="checkbox" data-col="unique"${k.unique ? ' checked' : ''}> Each value only once</label><label class="xp-check"><input type="checkbox" data-col="merge"${(dr.merge || {})[c] ? ' checked' : ''}> Equal neighbours look merged</label>${b.cols === 'pick' ? `<label class="xp-check"><input type="checkbox" data-col="brand"${(b.c || {})[c] ? ' checked' : ''}> Brand</label>` : ''}</details>`; }).join('')}
      <datalist id="xp-src">${book.sheets.filter((t) => t.dr && t !== s).flatMap((t) => { const q = X.dr(t), o = []; for (let c = q.c0; c <= q.c1; c++) o.push(`<option value="${esc((t.name + '.' + ((t.dr.cols[c] || {}).name || t.data[L(c) + q.h] || L(c))).replace(/\s+/g, '_'))}">`); return o; }).join('')}</datalist>
      <h4>Column groups</h4>${(dr.groups || []).map((g, i) => `<details class="xp-grp" data-g="${i}"${openCol === 'g' + i ? ' open' : ''}><summary><b>${esc(g.name)}</b> ${g.cols.map((c) => esc(nm(c))).join(', ')}</summary>${cols.map((c) => `<label class="xp-check"><input type="checkbox" data-gc="${c}"${g.cols.includes(c) ? ' checked' : ''}> ${esc(nm(c))}</label>`).join('')}<button type="button" class="dlg-btn" data-do="ungroup">Delete this group</button></details>`).join('')}
      <div class="xp-row"><input class="dlg-input" id="xp-gn" placeholder="New group, like grades"><button type="button" class="dlg-btn" data-do="group">Add</button></div><p class="xp-hint">Use a group like a column: sum(grades(row)), or select ${esc(s.name.replace(/\s+/g, '_'))}.grades.</p>
      <div class="xp-acts"><button type="button" class="dlg-btn" data-do="form">Form view</button><button type="button" class="dlg-btn" data-do="summary">Summary by group</button><button type="button" class="dlg-btn" data-do="query">Query window</button><button type="button" class="dlg-btn danger" data-do="off">Remove the data range</button></div>`;
  }

  // ---------- Sheets ----------
  const size = (s) => Object.keys(s.data).length;
  function sheetsTab() {
    const idx = book.sheets.map((s, i) => i); const b = (i) => { const s = book.sheets[i]; return `<button type="button" class="xp-sh${i === book.active ? ' on' : ''}${s.closed ? ' shut' : ''}" data-go="${i}"${s.tabColor ? ` style="--tab:${s.tabColor}"` : ''}><span>${esc(s.name)}</span><small>${s.closed ? 'closed' : size(s) + ' cells'}</small></button>`; };
    let h = ''; if (view === 'group') { const gs = new Map(); idx.forEach((i) => { const g = book.sheets[i].group || ''; if (!gs.has(g)) gs.set(g, []); gs.get(g).push(i); }); [...gs.keys()].sort((x, y) => x.localeCompare(y)).forEach((g) => { h += (g ? `<button type="button" class="xp-g" data-group="${esc(g)}" style="margin-left:${(g.split('/').length - 1) * 12}px">${FOLDER} ${esc(g)}</button>` : '') + `<div style="margin-left:${g ? g.split('/').length * 12 : 0}px">${gs.get(g).map(b).join('')}</div>`; }); } else h = idx.sort((x, y) => (view === 'size' ? size(book.sheets[y]) - size(book.sheets[x]) : 0)).map(b).join('');
    body.innerHTML = `<div class="xp-row"><button type="button" class="dlg-btn primary" data-do="newsheet">New sheet</button><select data-view aria-label="Show sheets by">${[['group', 'By group'], ['order', 'By order'], ['size', 'By size']].map(([k, t]) => `<option value="${k}"${view === k ? ' selected' : ''}>${t}</option>`).join('')}</select></div>${h}<p class="xp-hint">Right-click a sheet or a group for more. Closing a sheet puts its tab away, nothing is lost.</p>`;
  }
  async function rename(i) { const v = await promptDialog('Rename sheet', 'Name', book.sheets[i].name); if (v) { renameSheet(i, v.trim()); draw(); } }
  const after = () => { persistSheets(); drawSheetTabs(); X.side && X.side(); draw(); };
  const setGroup = (list, g) => { pushUndo(); list.forEach((s) => { if (g) s.group = g; else delete s.group; }); after(); };
  function onMenu(e) {
    const s = e.target.closest('[data-go]'), g = e.target.closest('[data-group]'); if (!s && !g) return; e.preventDefault(); e.stopPropagation(); const pt = { point: { x: e.clientX, y: e.clientY } };
    if (s) { const i = +s.dataset.go, o = book.sheets[i], groups = [...new Set(book.sheets.map((x) => x.group).filter(Boolean))].filter((x) => x !== o.group);
      openMenu(null, [{ label: 'Rename…', icon: 'pencil', run: () => rename(i) }, { label: 'Make a Copy', icon: 'table', run: () => { duplicateSheet(i); draw(); } }, { label: o.closed ? 'Open' : 'Close', icon: o.closed ? 'eye' : 'eyeOff', run: () => { X.setClosed(i, !o.closed); draw(); } }, { sep: true }, ...groups.map((x) => ({ label: 'Move to ' + x, icon: 'table', run: () => setGroup([o], x) })), { label: 'Move to a New Group…', icon: 'table', run: async () => { const v = await promptDialog('New group', 'Group name', '', 'Use Sales / 2026 for a group inside a group.'); if (v && v.trim()) setGroup([o], v.trim().replace(/\s*\/\s*/g, ' / ')); } }, o.group ? { label: 'Take Out of the Group', icon: 'table', run: () => setGroup([o], '') } : null, { sep: true }, { label: 'Delete', icon: 'trash', run: async () => { await deleteSheet(i); draw(); } }], pt); return; }
    const n = g.dataset.group, inside = book.sheets.filter((x) => x.group === n || (x.group || '').startsWith(n + ' / '));
    openMenu(null, [{ label: 'Rename Group…', icon: 'pencil', run: async () => { const v = await promptDialog('Rename group', 'Group name', n); if (v && v.trim()) { pushUndo(); inside.forEach((x) => { x.group = v.trim() + x.group.slice(n.length); }); after(); } } }, { label: 'Add a Sheet to It', icon: 'table', run: () => { const x = addSheet(); if (x) { x.group = n; after(); } } }, { sep: true }, { label: 'Delete Group, Keep Sheets', icon: 'trash', run: () => setGroup(inside, '') }, { label: 'Delete Group and Its Sheets…', icon: 'trash', run: async () => {
      if (inside.length >= book.sheets.length) { toast('A workbook needs at least one sheet!'); return; } if (!await confirmDialog('Delete Group', `Delete "${n}" and the ${inside.length} sheet${inside.length === 1 ? '' : 's'} in it? Formulas that use them will show #REF!.`, 'Delete', true)) return;
      pushUndo(); const act = sh().id; book.sheets = book.sheets.filter((x) => !inside.includes(x)); book.active = Math.max(0, book.sheets.findIndex((x) => x.id === act)); recalc(); initGrid(); after(); } }], pt);
  }

  // ---------- Options ----------
  function optionsTab() {
    const r = (k, v, t, hint) => `<label class="xp-check"><input type="radio" name="xp-${k}" data-pref="${k}" value="${v}"${(prefs[k] || '') === v ? ' checked' : ''}> <span>${t}${hint ? `<small>${hint}</small>` : ''}</span></label>`;
    body.innerHTML = `<h4>Pressing Enter</h4>${r('enterMode', '', 'Finishes the cell', 'Alt+Enter breaks the line')}${r('enterMode', 'lines', 'Opens the cell, then breaks the line', 'Alt+Enter finishes the cell')}
      <h4>After you finish a cell, go</h4>${r('enterMove', '', 'Down')}${r('enterMove', 'right', 'To the next column')}
      <h4>References when you copy or pull</h4>${r('refStyle', '', 'Like Excel', 'B1 moves, $B$1 stays')}${r('refStyle', 'brackets', 'Brackets move', 'B(row) moves, B1 stays')}
      <h4>Undo</h4><label class="xp-check"><input type="checkbox" data-pref="sheetUndo"${prefs.sheetUndo ? ' checked' : ''}> <span>Every sheet has its own undo</span></label>`;
  }

  // ---------- clicks and changes ----------
  function onClick(e) {
    const t = e.target.closest('[data-tab],[data-do],[data-go],[data-fn],[data-ref],.xp-x'); if (!t) return;
    if (t.classList.contains('xp-x')) { X.panel(); return; } if (t.dataset.tab) { tab = t.dataset.tab; draft = null; keep(); draw(); return; }
    if (t.dataset.go != null) { const i = +t.dataset.go; delete book.sheets[i].closed; drawSheetTabs(); switchSheet(i); draw(); return; }
    if (t.dataset.fn) { start(); if (!ta().value) ta().value = '='; put(t.dataset.fn + '('); return; } if (t.dataset.ref) { refMode = t.dataset.ref; seg(); ta().focus(); return; }
    const s = sh(), act = { submit, drop, head: () => X.setHeader(sel.act.r), form: () => X.form(), summary: () => X.summary(), query: () => X.queryWindow(), newsheet: () => { addSheet(); draw(); }, brandrows: () => { const R = rng(), l = []; for (let r = R.r0; r <= R.r1; r++) l.push(r); X.brand('row', l); }, off: () => { change(() => { delete s.dr; }, { rebuild: true }); X.paint(); draw(); },
      group: () => { const n = body.querySelector('#xp-gn').value.trim().replace(/\s+/g, '_'); if (!/^[A-Za-z_]\w*$/.test(n)) { toast('A group name is one word, like grades!'); return; } if (X.colsFor(s, n)) { toast('That name is already used by a column or a group!'); return; } const R = rng(), d = X.dr(s), cols = []; for (let c = Math.max(R.c0, d.c0); c <= Math.min(R.c1, d.c1); c++) cols.push(c); openCol = 'g' + (s.dr.groups || []).length; X.setDr((q) => { q.groups = [...(q.groups || []), { name: n, cols }]; }); },
      ungroup: () => { const i = +t.closest('[data-g]').dataset.g; openCol = null; X.setDr((q) => { q.groups = q.groups.filter((_, k) => k !== i); }); } }[t.dataset.do]; if (act) act();
  }
  function onChange(e) {
    const t = e.target, v = t.type === 'checkbox' ? t.checked : t.value;
    if (t.dataset.view !== undefined) { view = v; keep(); draw(); return; } if (t.dataset.pref) { prefs[t.dataset.pref] = v; savePrefs(); return; }
    if (t.dataset.set) { const k = t.dataset.set; if (k === 'h') { X.setHeader(Math.max(1, +v | 0)); return; } if (k === 'f') { X.setFooter(Math.max(0, +v | 0)); return; } X.setDr((d) => { if (k === 'rows' || k === 'cols' || k === 'color') d.brand = Object.assign({ rows: '', cols: '' }, d.brand, { [k]: v }); else d[k] = v; }); return; }
    const g = t.closest('[data-g]'); if (g && t.dataset.gc) { const i = +g.dataset.g, c = +t.dataset.gc; openCol = 'g' + i; X.setDr((d) => { d.groups = d.groups.map((x, k) => (k !== i ? x : { name: x.name, cols: v ? [...x.cols, c].sort((a, b) => a - b) : x.cols.filter((y) => y !== c) })); }); return; }
    const q = t.closest('[data-c]'); if (!q || !t.dataset.col) return; const c = +q.dataset.c, k = t.dataset.col; openCol = c;
    if (k === 'formula') { X.setFormula(c, v.trim()); return; } if (k === 'merge') { X.toggleMerge(c); return; } if (k === 'brand') { X.brand('col', [c], v); return; }
    X.setDr((d) => { d.cols = Object.assign({}, d.cols); d.cols[c] = Object.assign({}, d.cols[c], { [k]: k === 'name' ? v.trim().replace(/\s+/g, '_') : v }); }); if (k === 'src' && v && !X.source(sh(), c)) toast('I cannot find that column. Write it like products.name, and give that sheet a data range!');
  }
  setTimeout(() => { try { const m = JSON.parse(localStorage.getItem(KEY) || 'null'); if (m) { tab = TABS.some((t) => t[0] === m.tab) ? m.tab : tab; view = m.view || view; if (m.open && innerWidth >= 760) X.panel(tab); } } catch (e) { /* starts closed */ } }, 1100);
})();
