/* Imbuer, extras from the GitHub issues (part 2): one "data range" (dr) per sheet (#5, #14, #16).
   s.dr = { h: header row, f: footer row or 0, cols: { columnIndex: { name, type } }, table: true/false }
   - header, footer and last work as numbers in formulas (A@(last)), dr / dr.C / dr.3 / dr.alias / sheet.dr.alias point at the data under the header
   - header arrows: sort (a view first, then make it permanent), filter, alias, type
   - Form view shows one row at a time. */
(function () {
  'use strict';
  const X = (window.ImbuerXL = window.ImbuerXL || {});
  const FE = window.FormulaEngine;
  const L = (i) => FE.indexToCol(i);

  // ---------- the range ----------
  X.dr = (s) => {
    s = s || sh(); if (!s.dr) return null;
    const h = s.dr.h || 1; let c0 = 0, c1 = -1;
    for (let c = 0; c < s.cols; c++) { if (s.data[L(c) + h] !== undefined && s.data[L(c) + h] !== '') c1 = c; else if (c1 >= 0 && c > c1 + 1) break; }
    if (c1 < 0) c1 = Math.max(0, usedBounds(s).c1);
    let last = h;
    for (const k of Object.keys(s.data)) { if (s.data[k] === '') continue; const p = rcOf(k); if (p.c >= c0 && p.c <= c1 && p.r > last && (!s.dr.f || p.r < s.dr.f)) last = p.r; }
    return { h, f: s.dr.f || 0, c0, c1, last, first: h + 1 };
  };
  const colRef = (d, c) => L(c) + d.first + ':' + L(c) + d.last;
  function drTranslate(f, s, sheets) {
    if (typeof f !== 'string' || f[0] !== '=' || !/header|footer|last|\bdr\b/i.test(f)) return f;
    return f.split(/("(?:[^"]|"")*")/).map((part, i) => {
      if (i % 2) return part;
      const find = (nm) => book.sheets.find((x) => x.name.toLowerCase() === nm.toLowerCase());
      const colOf = (t, key) => {                       // dr.3, dr.C or a column alias
        const d = X.dr(t); if (!d) return null;
        if (/^\d+$/.test(key)) { const c = d.c0 + (+key) - 1; return c <= d.c1 ? c : null; }
        for (const k of Object.keys(t.dr.cols || {})) if ((t.dr.cols[k].name || '').toLowerCase() === key.toLowerCase()) return +k;
        if (/^[A-Za-z]{1,3}$/.test(key)) { const c = FE.colToIndex(key.toUpperCase()); return c >= d.c0 && c <= d.c1 ? c : null; }
        return null;
      };
      part = part.replace(/(?:\b([A-Za-z_][A-Za-z0-9_]*)\.)?\bdr(?:\.([A-Za-z0-9_]+))?(?![\w(])/g, (m, sn, key) => {
        const t = sn ? find(sn) : s; if (!t || !t.dr) return m;
        const d = X.dr(t), pre = sn ? t.name + '!' : '';
        if (!key) return pre + L(d.c0) + d.first + ':' + L(d.c1) + d.last;
        const c = colOf(t, key); return c == null ? '#REF!' : pre + colRef(d, c);
      });
      if (s.dr) {
        const d = X.dr(s);
        part = part.replace(/\b(header|footer|last)\b(?!\s*\()/gi, (m, w) => String(w.toLowerCase() === 'header' ? d.h : w.toLowerCase() === 'footer' ? (d.f || '#REF!') : d.last));
      }
      return part;
    }).join('');
  }
  const orig = FE.evaluateWorkbook;
  FE.evaluateWorkbook = function (sheets) {
    const fixed = sheets.map((s, si) => {
      const real = book.sheets[si]; if (!real) return s;
      let data = s.data, ch = false;
      for (const id of Object.keys(s.data)) { const v = s.data[id]; if (typeof v === 'string' && v[0] === '=' && /header|footer|last|\bdr\b/i.test(v)) { const t = drTranslate(v, real); if (t !== v) { if (!ch) { data = Object.assign({}, s.data); ch = true; } data[id] = t; } } }
      return ch ? Object.assign({}, s, { data }) : s;
    });
    return orig.call(this, fixed);
  };

  // ---------- setting it up ----------
  X.drDialog = async () => {
    const s = sh(), cur = s.dr || { h: sel.act.r, f: 0, cols: {}, table: true }, d = s.dr ? X.dr(s) : null;
    const ncols = d ? d.c1 : Math.max(0, usedBounds(s).c1);
    let rows = '';
    for (let c = 0; c <= ncols; c++) { const k = (cur.cols || {})[c] || {}; rows += `<tr><td>${L(c)}</td><td><input class="dlg-input" data-a="${c}" value="${escapeHtml(k.name || '')}" placeholder="name"></td><td><select data-t="${c}">${['', 'text', 'number', 'date', 'yes/no'].map((t) => `<option value="${t}"${t === (k.type || '') ? ' selected' : ''}>${t || 'any'}</option>`).join('')}</select></td></tr>`; }
    const r = await openDialog({ title: 'Data Range', width: 460, body: `<label class="dlg-field"><span>Header row</span><input class="dlg-input" id="dr-h" value="${cur.h}"></label><label class="dlg-field"><span>Footer row (optional, 0 for none)</span><input class="dlg-input" id="dr-f" value="${cur.f || 0}"></label><label class="dlg-field"><span><input type="checkbox" id="dr-t"${cur.table !== false ? ' checked' : ''}> Table look for the header</span></label><p class="dlg-hint">Give columns a name so you can write <b>dr.price</b> or <b>sheet.dr.price</b>. In formulas, <b>header</b>, <b>footer</b> and <b>last</b> are row numbers.</p><table class="dr-cols">${rows}</table><label class="dlg-field"><span><input type="checkbox" id="dr-off"> Remove the data range from this sheet</span></label>`, buttons: [{ label: 'Save', value: 'ok', primary: true }, { label: 'Cancel', value: null }] });
    if (r.value !== 'ok') return;
    const el = r.el;
    change(() => {
      if (el.querySelector('#dr-off').checked) { delete s.dr; return; }
      const cols = {};
      el.querySelectorAll('[data-a]').forEach((i) => { const c = +i.dataset.a, t = el.querySelector(`[data-t="${c}"]`).value; const was = ((s.dr || {}).cols || {})[c]; if (i.value.trim() || t || was) cols[c] = Object.assign({}, was, { name: i.value.trim().replace(/\s+/g, '_'), type: t }); });
      s.dr = Object.assign({}, s.dr, { h: Math.max(1, +el.querySelector('#dr-h').value | 0), f: Math.max(0, +el.querySelector('#dr-f').value | 0), cols, table: el.querySelector('#dr-t').checked });
    }, { rebuild: true });
    toast(s.dr ? 'Data range saved!' : 'Data range removed!'); X.paint();
  };

  // ---------- header arrows ----------
  let layer = null;
  X.paint = () => {
    if (layer) layer.remove(); layer = null;
    const s = sh(), d = s.dr && X.dr(s), host = document.getElementById('grid-inner');
    if (!d || !host) return;
    layer = document.createElement('div'); layer.id = 'dr-layer'; layer.style.cssText = 'position:absolute;left:0;top:0;pointer-events:none;z-index:6';
    for (let c = d.c0; c <= d.c1; c++) {
      let rc; try { rc = cellRect(d.h, c); } catch (e) { continue; }
      const b = document.createElement('button'); b.className = 'dr-arrow'; b.textContent = '▾'; b.title = 'Column menu';
      b.style.cssText = `left:${rc.x + rc.w - 18}px;top:${rc.y + 2}px`; b.addEventListener('mousedown', (e) => e.stopPropagation()); b.addEventListener('click', (e) => { e.stopPropagation(); X.headMenu(c, b); });
      layer.appendChild(b);
    }
    host.appendChild(layer);
  };
  X.headMenu = (c, anchor) => {
    const s = sh(), d = X.dr(s), k = (s.dr.cols || {})[c] || {};
    const items = [
      { header: (k.name || L(c)) + (k.type ? ' · ' + k.type : '') },
      { label: 'Sort A to Z (view)', icon: 'sortAsc', run: () => X.sortView(c, 1) },
      { label: 'Sort Z to A (view)', icon: 'sortDesc', run: () => X.sortView(c, -1) },
      { label: 'Filter…', icon: 'funnel', run: () => X.filterCol(c) },
      { label: 'Show all rows', icon: 'eye', run: () => X.showAll() },
      { sep: true },
      { label: 'Rename column (alias)…', icon: 'pencil', run: async () => { const v = await promptDialog('Column name', 'Name for column ' + L(c), k.name || ''); if (v === null) return; change(() => { s.dr.cols = s.dr.cols || {}; s.dr.cols[c] = Object.assign({}, s.dr.cols[c], { name: v.trim().replace(/\s+/g, '_') }); }); } },
      { label: 'Data type…', icon: 'table', run: async () => { const v = await promptDialog('Data type', 'text, number, date or yes/no (empty for any)', k.type || ''); if (v === null) return; change(() => { s.dr.cols = s.dr.cols || {}; s.dr.cols[c] = Object.assign({}, s.dr.cols[c], { type: v.trim().toLowerCase() }); }); } },
      { sep: true },
      { label: 'Group by this column (view)', icon: 'sortFilter', run: () => X.groupBy(c) },
      { label: ((s.dr.merge || {})[c] ? 'Stop merging' : 'Merge') + ' equal cells (look only)', icon: 'table', run: () => X.toggleMerge(c) },
      { label: 'Summary by group…', icon: 'table', run: () => { selectCell(d.h, c); X.summary(); } },
      s.dr.brand && s.dr.brand.cols === 'pick' ? { label: ((s.dr.brand.c || {})[c] ? 'Stop branding' : 'Brand') + ' this column', icon: 'format', run: () => X.brand('col', [c]) } : null,
      { label: 'Column formula…', icon: 'pencil', run: async () => { const v = await promptDialog('Column formula', 'Formula for every row of this column', k.formula || '', 'Like price(row) * amount(row), or C(row) * 2. Leave it empty to remove it.'); if (v !== null) X.setFormula(c, v.trim()); } },
      { label: 'More column settings…', icon: 'table', run: () => X.panel('data', c) },
      { label: 'Form view…', icon: 'table', run: () => X.form() },
    ];
    openMenu(anchor, items, {});
  };
  const rowsOf = (s, d) => { const a = []; for (let r = d.first; r <= d.last; r++) a.push(r); return a; };
  const cmpVals = (a, b) => { const na = +a, nb = +b; if (a !== '' && b !== '' && !isNaN(na) && !isNaN(nb)) return na - nb; return String(a).localeCompare(String(b), undefined, { numeric: true }); };
  // sorting is a view first: the old order is kept so you can go back, or press "Make permanent"
  let pending = null;
  X.sortView = (c, dir) => {
    const s = sh(), d = X.dr(s), rs = rowsOf(s, d); if (rs.length < 2) return;
    const snap = rs.map((r) => { const o = {}; for (let cc = d.c0; cc <= d.c1; cc++) { const id = L(cc) + r; o[cc] = { v: s.data[id], st: s.styles[id] }; } return o; });
    if (!pending || pending.sheet !== s.id) pending = { sheet: s.id, before: snap, d };
    const was = (pending && pending.order) || {};
    const idx = rs.map((_, i) => i), vals = rs.map((r) => { const v = s.data[L(c) + r]; return v === undefined ? '' : (calc && calc.values[book.active] && calc.values[book.active][L(c) + r] !== undefined ? calc.values[book.active][L(c) + r] : v); });
    idx.sort((a, b) => dir * cmpVals(vals[a], vals[b]) || a - b);
    change(() => { rs.forEach((r, i) => { for (let cc = d.c0; cc <= d.c1; cc++) { const id = L(cc) + r, src = snap[idx[i]][cc]; if (src.v === undefined) delete s.data[id]; else s.data[id] = src.v; if (src.st) s.styles[id] = src.st; else delete s.styles[id]; } }); }, { rebuild: true });
    pending.order = {}; rs.forEach((r, i) => { pending.order[r] = was[rs[idx[i]]] || rs[idx[i]]; });
    showBar(); X.paint();
  };
  X.pending = () => pending;
  function showBar() {
    let bar = document.getElementById('dr-bar'); if (bar) bar.remove();
    if (!pending) return;
    bar = document.createElement('div'); bar.id = 'dr-bar'; bar.innerHTML = '<span>Sorted view</span><button data-a="keep">Make permanent</button><button data-a="undo">Back to the old order</button>';
    bar.addEventListener('click', (e) => { const a = e.target.dataset && e.target.dataset.a; if (!a) return;
      if (a === 'undo') { const s = sh(), p = pending; change(() => { for (let i = 0; i < p.before.length; i++) for (let cc = p.d.c0; cc <= p.d.c1; cc++) { const id = L(cc) + (p.d.first + i), src = p.before[i][cc]; if (src.v === undefined) delete s.data[id]; else s.data[id] = src.v; if (src.st) s.styles[id] = src.st; else delete s.styles[id]; } }, { rebuild: true }); }
      pending = null; bar.remove(); X.paint(); if (a === 'keep') toast('The new order is permanent!'); });
    document.body.appendChild(bar);
  }
  X.filterCol = async (c) => {
    const s = sh(), d = X.dr(s), v = await promptDialog('Filter', 'Show only rows where ' + L(c) + ' contains…', ''); if (v === null) return;
    const q = v.toLowerCase();
    change(() => { for (const r of rowsOf(s, d)) { const t = String(s.data[L(c) + r] === undefined ? '' : s.data[L(c) + r]).toLowerCase(); if (q && !t.includes(q)) s.hiddenRows[r] = 1; else delete s.hiddenRows[r]; } }, { rebuild: true });
    toast(q ? 'Filtered! Use "Show all rows" to bring everything back!' : 'All rows are showing!');
  };
  X.showAll = () => { const s = sh(), d = X.dr(s); change(() => { for (const r of rowsOf(s, d)) delete s.hiddenRows[r]; }, { rebuild: true }); };

  // ---------- form view: one row at a time ----------
  X.form = async () => {
    const s = sh(), d = X.dr(s); if (!d) { toast('Set up a data range first!'); return; }
    let r = Math.min(Math.max(sel.act.r, d.first), d.last);
    const draw = (el) => {
      const dd = X.dr(s); let h = '';
      for (let c = dd.c0; c <= dd.c1; c++) { const k = (s.dr.cols || {})[c] || {}, id = L(c) + r, raw = s.data[id] === undefined ? '' : s.data[id]; h += `<label class="dlg-field"><span>${escapeHtml(String(s.data[L(c) + dd.h] || k.name || L(c)))}${k.type ? ' (' + k.type + ')' : ''}</span><input class="dlg-input" data-c="${c}" value="${escapeHtml(String(raw))}"></label>`; }
      el.querySelector('.fv-body').innerHTML = h; el.querySelector('.fv-n').textContent = 'Row ' + (r - dd.first + 1) + ' of ' + (dd.last - dd.first + 1);
    };
    const save = (el) => change(() => { el.querySelectorAll('[data-c]').forEach((i) => { const id = L(+i.dataset.c) + r; if (i.value === '') delete s.data[id]; else s.data[id] = i.value; }); });
    await openDialog({ title: 'Form view', width: 440, body: '<div class="fv-nav"><button class="dlg-btn" data-n="-1">◀</button> <b class="fv-n"></b> <button class="dlg-btn" data-n="1">▶</button> <button class="dlg-btn" data-n="new">+ New row</button></div><div class="fv-body"></div>', buttons: [{ label: 'Done', value: 'ok', primary: true }],
      onOpen: (el) => { draw(el); el.addEventListener('click', (e) => { const n = e.target.dataset && e.target.dataset.n; if (!n) return; save(el); const dd = X.dr(s); if (n === 'new') r = dd.last + 1; else r = Math.min(Math.max(r + +n, dd.first), dd.last); draw(el); }); },
      validate: (el) => { save(el); } });
    if (typeof recalc === 'function') { recalc(); renderAll(true); }
  };
  const rA = window.renderAll; if (typeof rA === 'function') { window.renderAll = function () { const o = rA.apply(this, arguments); try { X.paint(); } catch (e) {} return o; }; }
  setTimeout(() => { try { X.paint(); } catch (e) {} }, 800);
})();
