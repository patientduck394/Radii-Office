/* Imbuer, extras from the GitHub issues (part 1): insert many rows or columns at once (#6), "Pull to…" (#8) and a graphical F4 button for fixed references (#11).
   Everything here sits beside the existing code: it uses the app's own globals (rng, sh, change, structuralChange, applyFill, openMenu, promptDialog) and never changes how a sheet is saved. */
(function () {
  'use strict';
  const X = (window.ImbuerXL = window.ImbuerXL || {});
  const parseA1 = (t) => { const m = /^\$?([A-Za-z]{1,3})\$?(\d+)$/.exec(String(t).trim()); return m ? { r: +m[2], c: colIdx(m[1].toUpperCase()) } : null; };

  // ---------- #6: insert a number of rows or columns ----------
  async function askCount(title, label) {
    const v = await promptDialog(title, label, '1', 'Type a number from 1 to 1000.');
    if (v === null) return 0;
    const n = Math.round(+v);
    if (!(n >= 1 && n <= 1000)) { toast('Type a number from 1 to 1000!'); return 0; }
    return n;
  }
  X.insertRows = async (where) => {
    const R = rng(), s = sh(), n = await askCount('Insert rows ' + where, 'How many rows?');
    if (!n) return;
    if (s.rows + n > MAX_ROWS) { toast('That would go past ' + MAX_ROWS + ' rows!'); return; }
    const at = where === 'end' ? lastRow() + 1 : where === 'above' ? R.r0 : R.r1 + 1;
    change(() => { structuralChange('row', at, n); if (where === 'end' && limitedOn()) sh().limR = Math.min(sh().rows, at - 1 + n); }, { rebuild: true });
    toast('Inserted ' + n + ' row' + (n > 1 ? 's' : '') + (where === 'end' ? ' at the end!' : ' ' + where + '!'));
  };
  X.insertCols = async (where) => {
    const R = rng(), s = sh(), n = await askCount(where === 'end' ? 'Add columns' : 'Insert columns ' + where, 'How many columns?');
    if (!n) return;
    if (s.cols + n > MAX_COLS) { toast('That would go past ' + MAX_COLS + ' columns!'); return; }
    const at = where === 'end' ? lastCol() + 1 : where === 'left' ? R.c0 : R.c1 + 1;
    change(() => { structuralChange('col', at, n); if (where === 'end' && limitedOn()) sh().limC = Math.min(sh().cols, at + n); }, { rebuild: true });
    toast((where === 'end' ? 'Added ' : 'Inserted ') + n + ' column' + (n > 1 ? 's' : '') + '!');
  };
  // right-click the + at the end of the columns or rows
  document.addEventListener('contextmenu', (e) => {
    const t = e.target.closest && e.target.closest('.addc, .addr');
    if (!t) return;
    e.preventDefault(); e.stopPropagation();
    const col = t.classList.contains('addc');
    openMenu(null, [{ label: col ? 'Add Several Columns…' : 'Add Several Rows…', icon: 'insertRow', run: () => (col ? X.insertCols('end') : X.insertRows('end')) }], { point: { x: e.clientX, y: e.clientY } });
  }, true);

  // ---------- #8: pull the selection to a cell you type ----------
  X.pullTo = async () => {
    const S = rng(), s = sh();
    const v = await promptDialog('Pull to…', 'Pull the selection to which cell? (like B20)', '', 'Formulas move with it, just like dragging the corner dot. Pull down, up, left or right.');
    if (!v) return;
    const t = parseA1(v);
    if (!t) { toast('Type a cell like B20!'); return; }
    const below = t.r - S.r1, above = S.r0 - t.r, right = t.c - S.c1, left = S.c0 - t.c, best = Math.max(below, above, right, left);
    if (best <= 0) { toast('Pick a cell below, above, left or right of the selection!'); return; }
    const T = { ...S };
    if (best === below) T.r1 = Math.min(t.r, s.rows); else if (best === above) T.r0 = Math.max(1, t.r); else if (best === right) T.c1 = Math.min(t.c, s.cols - 1); else T.c0 = Math.max(0, t.c);
    applyFill(S, T);
    toast('Pulled to ' + getColumnName(T.c1) + T.r1 + '!');
  };
  document.addEventListener('contextmenu', (e) => {
    if (!(e.target.closest && e.target.closest('#fill-handle'))) return;
    e.preventDefault(); e.stopPropagation();
    openMenu(null, [{ label: 'Pull to…', icon: 'fillDown', run: X.pullTo }], { point: { x: e.clientX, y: e.clientY } });
  }, true);

  // ---------- #11: a button for F4 ----------
  // Lock on = the reference under the caret (and the ones you point at with the mouse) are fixed, in the chosen way. Lock off = back to a moving (relative) reference.
  const fix = (X.fix = { on: false, mode: 'both' });
  const refAt = (inp, pos) => { const refs = FormulaEngine.refsIn(inp.value); return refs.find((x) => pos >= x.s && pos <= x.e && x.ref.kind === 'cell'); };
  function restyle(inp, hit, on) {
    const bang = hit.text.lastIndexOf('!'), pre = bang >= 0 ? hit.text.slice(0, bang + 1) : '', m = /^\$?([A-Za-z]+)\$?(\d+)$/.exec(hit.text.slice(pre.length));
    if (!m) return null;
    const nb = (on && fix.mode !== 'row' ? '$' : '') + m[1] + (on && fix.mode !== 'col' ? '$' : '') + m[2];
    inp.value = inp.value.slice(0, hit.s) + pre + nb + inp.value.slice(hit.e);
    const end = hit.s + pre.length + nb.length; inp.setSelectionRange(end, end); edInput(inp.id === 'formula-input');
    return end;
  }
  function paintFix() {
    const b = document.getElementById('fx-fix'), m = document.getElementById('fx-fixmode');
    if (b) { b.classList.toggle('on', fix.on); b.title = fix.on ? 'Fixed reference mode is on: references stay put when you copy or drag. Click to go back to moving references.' : 'Click to fix the reference you are typing (like F4), then use the button beside it to choose what to fix.'; }
    if (m) { m.textContent = fix.mode === 'both' ? '$A$1' : fix.mode === 'col' ? '$A1' : 'A$1'; m.title = 'What gets fixed: ' + (fix.mode === 'both' ? 'column and row' : fix.mode === 'col' ? 'the column only' : 'the row only') + ' (click to change)'; }
  }
  function toggleFix() {
    if (!isEditing()) { toast('Type a formula first, then click the lock to fix a reference!'); return; }
    fix.on = !fix.on; paintFix();
    const inp = activeInput(), hit = refAt(inp, inp.selectionStart); if (hit) restyle(inp, hit, fix.on);
    inp.focus();
  }
  function cycleMode() { fix.mode = fix.mode === 'both' ? 'col' : fix.mode === 'col' ? 'row' : 'both'; paintFix(); if (fix.on && isEditing()) { const inp = activeInput(), hit = refAt(inp, inp.selectionStart); if (hit) restyle(inp, hit, true); inp.focus(); } }
  function init() {
    const b = document.getElementById('fx-fix'), m = document.getElementById('fx-fixmode');
    if (!b || !m) return;
    [b, m].forEach((x) => x.addEventListener('mousedown', (e) => e.preventDefault()));   // keep the caret where it is in the formula
    b.addEventListener('click', toggleFix); m.addEventListener('click', cycleMode); paintFix();
    // references you point at with the mouse come in fixed when the lock is on
    const orig = window.insertPointRef;
    if (typeof orig === 'function') window.insertPointRef = function (R, si) { orig.apply(this, arguments); if (fix.on && pointRef) { const inp = activeInput(), hit = refAt(inp, pointRef.e - 1); if (hit && hit.s >= pointRef.s) { const end = restyle(inp, hit, true); if (end != null) pointRef = { s: pointRef.s, e: end, R, si }; } } };
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else init();
})();

/* ---------- #13: the new way to write references ----------
   C@(row+1)       column C, the row of this cell plus one (moves when copied)
   column_C        the whole column C       row_2   the whole row 2
   sheet_name.A1   a cell on another sheet  (one-word sheet names, underscores instead of spaces)
   These are turned into the normal syntax (C5, C:C, sheet_name!A1) just before the sheet is worked out, so nothing saved changes. */
(function () {
  'use strict';
  const FE = window.FormulaEngine; if (!FE || FE.__xl) return; FE.__xl = true;
  const colName = (i) => FE.indexToCol(i);
  function translate(f, row, col, names) {
    if (typeof f !== 'string' || f[0] !== '=' || !/[@_.]/.test(f)) return f;
    // keep text in "quotes" as it is
    return f.split(/("(?:[^"]|"")*")/).map((part, i) => {
      if (i % 2) return part;
      part = part.replace(/(\$?[A-Za-z]{1,3})@\(\s*([^()]*?)\s*\)/g, (m, c, ex) => {      // C@(row+1)
        const e = ex.replace(/\brow\b/gi, String(row)).replace(/\bcol(?:umn)?\b/gi, String(col + 1));
        if (!/^[\d+\-*\s]+$/.test(e)) return m;
        let v; try { v = Function('"use strict";return (' + e + ')')(); } catch (x) { return m; }
        return Number.isFinite(v) && v >= 1 ? c + Math.round(v) : '#REF!';
      });
      part = part.replace(/(\$?[A-Za-z]{1,3})@(row)\b/gi, (m, c) => c + row);                 // C@row
      part = part.replace(/\bcolumn_([A-Za-z]{1,3})\b/gi, (m, c) => c.toUpperCase() + ':' + c.toUpperCase());
      part = part.replace(/\brow_(\d+)\b/gi, (m, n) => n + ':' + n);
      part = part.replace(/\b([A-Za-z_][A-Za-z0-9_]*)\.(\$?[A-Za-z]{1,3}\$?\d+)\b/g, (m, sn, ref) => names.has(sn.toLowerCase()) ? names.get(sn.toLowerCase()) + '!' + ref : m);   // sheet_name.A1
      return part;
    }).join('');
  }
  const orig = FE.evaluateWorkbook;
  FE.evaluateWorkbook = function (sheets) {
    const names = new Map(); sheets.forEach((s) => { if (/^[A-Za-z_][A-Za-z0-9_]*$/.test(s.name)) names.set(s.name.toLowerCase(), s.name); });
    const fixed = sheets.map((s) => {
      let data = s.data, changed = false;
      for (const id of Object.keys(s.data)) {
        const v = s.data[id];
        if (typeof v === 'string' && v[0] === '=' && /[@_.]/.test(v)) {
          const p = FE.parseCellRef(id); if (!p) continue;
          const t = translate(v, p.row, p.col, names);
          if (t !== v) { if (!changed) { data = Object.assign({}, s.data); changed = true; } data[id] = t; }
        }
      }
      return changed ? Object.assign({}, s, { data }) : s;
    });
    return orig.call(this, fixed);
  };
  FE.translateRefs = translate;
})();
