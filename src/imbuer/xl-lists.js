/* Imbuer, extras from the GitHub issues (part 3): several named dropdown lists (#7) and cells that react to a click (#9).
   book.lists = [{ name, group, src }]  (src is items, one per line, or a range like =Sheet2!A1:A9)
   A cell can use the list "@nails" (one list) or "@*" (every list: pick a list name first, then an item).
   s.cat[cell] remembers which list a value came from, and B8.type / B8.cat gives that list's name in a formula.
   s.react[cell] = { kind: 'url' | 'sheet' | 'code', target, label } puts a button in the cell. */
(function () {
  'use strict';
  const X = (window.ImbuerXL = window.ImbuerXL || {}), FE = window.FormulaEngine, esc = escapeHtml;
  const lists = () => (book.lists = book.lists || []);
  const itemsOf = (l) => {
    const src = String(l.src || '').trim();
    if (src[0] === '=' && window.ImbuerPro) return ImbuerPro.listItems({ list: src });
    return src.split(/\n|,/).map((x) => x.trim()).filter(Boolean);
  };
  X.listItemsOf = (src) => {
    if (src === '@*') { const o = []; lists().forEach((l) => itemsOf(l).forEach((i) => { if (!o.includes(i)) o.push(i); })); return o; }
    const l = lists().find((x) => '@' + x.name === src); return l ? itemsOf(l) : [];
  };
  // ---------- the manager ----------
  const toText = () => lists().map((l) => `[${l.name}${l.group ? ' | ' + l.group : ''}]\n${l.src}`).join('\n\n');
  const fromText = (t) => { const out = []; let cur = null; t.split('\n').forEach((ln) => { const m = /^\[([^\]|]+?)\s*(?:\|\s*([^\]]*))?\]\s*$/.exec(ln.trim()); if (m) { cur = { name: m[1].trim().replace(/\s+/g, '_'), group: (m[2] || '').trim(), src: '' }; out.push(cur); } else if (cur && ln.trim() !== '') cur.src += (cur.src ? '\n' : '') + ln.trim(); }); return out; };
  X.listsDialog = async () => {
    const r = await openDialog({ title: 'Dropdown Lists', width: 520, body: `<p class="dlg-hint">Each list starts with <b>[name | group]</b>, then one item per line, or a range like <b>=Sheet2!A1:A9</b>. The order here is the order in the dropdown.</p><textarea class="dlg-input" id="ls-t" rows="14" spellcheck="false" style="width:100%;font-family:ui-monospace,Menlo,monospace">${esc(toText() || '[nails | Hardware]\n2cm nail\n3cm nail\n\n[screws | Hardware]\nM3 screw\nM4 screw')}</textarea><label class="dlg-field"><span><input type="checkbox" id="ls-use"> Use all these lists in the selected cells (names first, then the items)</span></label>`, buttons: [{ label: 'Save', value: 'ok', primary: true }, { label: 'Cancel', value: null }] });
    if (r.value !== 'ok') return;
    const el = r.el, parsed = fromText(el.querySelector('#ls-t').value), use = el.querySelector('#ls-use').checked;
    change(() => {
      book.lists = parsed;
      if (use) { const R = rng(), s = sh(); s.validation = (s.validation || []).filter((x) => !(x.range.r0 >= R.r0 && x.range.r1 <= R.r1 && x.range.c0 >= R.c0 && x.range.c1 <= R.c1)); s.validation.push({ range: { r0: R.r0, r1: R.r1, c0: R.c0, c1: R.c1 }, type: 'list', op: 'between', v1: '', v2: '', list: '@*', blank: true, dropdown: true, alert: 'stop', errTitle: '', errMsg: '', inTitle: '', inMsg: '' }); }
    });
    toast('Lists saved: ' + parsed.length + '!'); if (window.ImbuerPro && ImbuerPro.updateDvUi) try { ImbuerPro.updateDvUi(); } catch (e) {}
  };
  // ---------- the picker: names (grouped) first, then the list, with Back and a filter box ----------
  let pop = null;
  X.closePick = () => { if (pop) pop.remove(); pop = null; };
  X.pickList = (rule, rc) => {
    if (pop) { X.closePick(); return; }
    const inner = document.getElementById('grid-inner'), single = rule.list !== '@*', r = sel.act.r, c = sel.act.c;
    let view = single ? { name: rule.list.slice(1) } : null;
    pop = document.createElement('div'); pop.id = 'xl-pick'; pop.style.left = rc.x + 'px'; pop.style.top = (rc.y + rc.h + 1) + 'px';
    pop.addEventListener('mousedown', (e) => { if (e.target.tagName !== 'INPUT') e.preventDefault(); });
    const put = (val, cat) => { X.closePick(); change(() => { setRaw(sh(), r, c, val); const s = sh(); s.cat = s.cat || {}; if (cat) s.cat[idOf(r, c)] = cat; else delete s.cat[idOf(r, c)]; }); animCell(r, c, 'in'); };
    const draw = (q) => {
      q = (q || '').toLowerCase(); let h = '';
      if (!view) {
        let g = null; lists().forEach((l, i) => { if (q && !l.name.toLowerCase().includes(q)) return; if ((l.group || '') !== g) { g = l.group || ''; if (g) h += `<div class="xl-g">${esc(g)}</div>`; } h += `<button class="xl-i" data-l="${i}">${esc(l.name)} <small>${itemsOf(l).length}</small></button>`; });
        if (!h) h = '<div class="xl-e">No lists yet. Make some in Data > Dropdown Lists!</div>';
      } else {
        const l = lists().find((x) => x.name === view.name); const its = l ? itemsOf(l) : [];
        h = (single ? '' : `<button class="xl-b" data-back="1">← ${esc(view.name)}</button>`); its.forEach((it, i) => { if (!q || it.toLowerCase().includes(q)) h += `<button class="xl-i" data-v="${i}">${esc(it)}</button>`; });
      }
      pop.querySelector('.xl-list').innerHTML = h;
    };
    pop.innerHTML = '<input class="xl-f" placeholder="Filter…"><div class="xl-list"></div>'; draw('');
    const f = pop.querySelector('.xl-f'); f.addEventListener('input', () => draw(f.value));
    pop.addEventListener('click', (e) => { const b = e.target.closest('button'); if (!b) return;
      if (b.dataset.back) { view = null; f.value = ''; draw(''); return; }
      if (b.dataset.l != null) { view = { name: lists()[+b.dataset.l].name }; f.value = ''; draw(''); return; }
      if (b.dataset.v != null) { const l = lists().find((x) => x.name === view.name); put(itemsOf(l)[+b.dataset.v], l.name); } });
    inner.appendChild(pop); f.focus();
    setTimeout(() => document.addEventListener('mousedown', function off(e) { if (!pop || pop.contains(e.target)) return; X.closePick(); document.removeEventListener('mousedown', off); }), 0);
  };
  // ---------- B8.type / B8.cat ----------
  const prev = FE.evaluateWorkbook;
  FE.evaluateWorkbook = function (sheets) {
    const fixed = sheets.map((s, si) => {
      const real = book.sheets[si]; let data = s.data, ch = false;
      for (const id of Object.keys(s.data)) { const v = s.data[id]; if (typeof v === 'string' && v[0] === '=' && /\.(type|cat)\b/i.test(v)) {
        const t = v.replace(/\b(?:([A-Za-z_][A-Za-z0-9_]*)\.)?(\$?[A-Z]{1,3}\$?\d+)\.(?:type|cat)\b/gi, (m, sn, ref) => { const sheet = sn ? book.sheets.find((x) => x.name.toLowerCase() === sn.toLowerCase()) : real; if (!sheet) return m; const k = ref.replace(/\$/g, '').toUpperCase(); let cat = (sheet.cat || {})[k]; if (!cat) { const val = String(sheet.data[k] === undefined ? '' : sheet.data[k]); const l = lists().find((x) => itemsOf(x).includes(val)); cat = l ? l.name : ''; } return '"' + cat + '"'; });
        if (t !== v) { if (!ch) { data = Object.assign({}, s.data); ch = true; } data[id] = t; } } }
      return ch ? Object.assign({}, s, { data }) : s;
    });
    return prev.call(this, fixed);
  };
  // ---------- #9: react to a click ----------
  X.runCode = (code) => {
    const s = sh(); let n = 0;
    String(code || '').split(/\n|;(?![^"]*"[^"]*(?:"[^"]*"[^"]*)*$)/).map((x) => x.trim()).filter(Boolean).forEach((ln) => {
      if (/^(insert|update|delete|select)\b/i.test(ln) && X.sql) { X.sql(ln); n++; return; }
      const m = /^\$?([A-Za-z]{1,3}\$?\d+)\s*=\s*(.+)$/.exec(ln); if (!m) return;
      const id = m[1].replace(/\$/g, '').toUpperCase(), p = rcOf(id), val = FE.computeFormula('=' + m[2], s.data);
      change(() => setRaw(s, p.r, p.c, typeof val === 'number' || typeof val === 'string' ? String(val) : '')); n++;
    });
    return n;
  };
  const rx = (s) => (s.react = s.react || {});
  X.reactDialog = async () => {
    const s = sh(), id = idOf(sel.act.r, sel.act.c), cur = rx(s)[id] || { kind: 'url', target: '', label: '' };
    const r = await openDialog({ title: 'React to Click · ' + id, width: 440, body: `<label class="dlg-field"><span>What happens</span><select class="dlg-input" id="rx-k">${[['url', 'Open a web address or file'], ['sheet', 'Go to another sheet or cell'], ['code', 'Run code (like A1 = A1 + 1)'], ['', 'Nothing (remove the button)']].map(([v, t]) => `<option value="${v}"${v === cur.kind ? ' selected' : ''}>${t}</option>`).join('')}</select></label><label class="dlg-field"><span>Address, sheet!cell or code</span><textarea class="dlg-input" id="rx-t" rows="3" spellcheck="false">${esc(cur.target)}</textarea></label><label class="dlg-field"><span>Button text</span><input class="dlg-input" id="rx-l" value="${esc(cur.label || '')}" placeholder="Go"></label>`, buttons: [{ label: 'Save', value: 'ok', primary: true }, { label: 'Cancel', value: null }] });
    if (r.value !== 'ok') return;
    const k = r.el.querySelector('#rx-k').value;
    change(() => { if (!k) delete rx(s)[id]; else rx(s)[id] = { kind: k, target: r.el.querySelector('#rx-t').value.trim(), label: r.el.querySelector('#rx-l').value.trim() }; }); X.paintRx();
  };
  let rl = null;
  X.paintRx = () => {
    if (rl) rl.remove(); rl = null;
    const s = sh(), ks = Object.keys(s.react || {}), host = document.getElementById('grid-inner'); if (!ks.length || !host) return;
    rl = document.createElement('div'); rl.style.cssText = 'position:absolute;left:0;top:0;pointer-events:none;z-index:6';
    ks.forEach((id) => { const p = rcOf(id), a = s.react[id]; let rc; try { rc = cellRect(p.r, p.c); } catch (e) { return; } if (!rc || !rc.w) return;
      const b = document.createElement('button'); b.className = 'xl-rx'; b.textContent = a.label || (a.kind === 'code' ? '▶' : a.kind === 'sheet' ? '↪' : '↗'); b.title = a.kind + ': ' + a.target;
      b.style.cssText = `left:${rc.x + rc.w - 4}px;top:${rc.y + Math.max(1, (rc.h - 20) / 2)}px;transform:translateX(-100%)`;
      b.addEventListener('mousedown', (e) => e.stopPropagation());
      b.addEventListener('click', (e) => { e.stopPropagation(); X.fire(a); });
      rl.appendChild(b); });
    host.appendChild(rl);
  };
  X.fire = (a) => {
    if (a.kind === 'url') { let u = a.target; if (!/^[a-z][a-z0-9+.-]*:/i.test(u)) u = /^[\w.-]+\.[a-z]{2,}/i.test(u) ? 'https://' + u : u; window.open(u, '_blank', 'noopener'); }
    else if (a.kind === 'sheet') { if (window.ImbuerPro) ImbuerPro.followLink({ url: '#' + a.target.replace(/^#/, '') }); }
    else if (a.kind === 'code') { const n = X.runCode(a.target); toast(n ? 'Done!' : 'Nothing to run!'); }
  };
  const rA2 = window.renderAll; if (typeof rA2 === 'function') window.renderAll = function () { const o = rA2.apply(this, arguments); try { X.paintRx(); } catch (e) {} return o; };
  setTimeout(() => { try { X.paintRx(); } catch (e) {} }, 900);
})();
