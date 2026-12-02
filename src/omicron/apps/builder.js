/* Omicron App Builder: the editor. A project is { name, vars, nodes: [ { id, type, name, parent, props, script: [ { x, y, blocks: [] } ] } ] }.
   The left list is the node tree, the middle is the live screen, the right is the node's properties, and the bottom is its block script (drag blocks from the palette). */
(function () {
  'use strict';
  const $ = (id) => document.getElementById(id);
  const el = (t, c, h) => { const e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; };
  const esc = (s) => String(s == null ? '' : s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const clone = (o) => JSON.parse(JSON.stringify(o));
  let proj = null, sel = null, rt = null, running = false, uidN = 1;
  // ---------- node types ----------
  const TYPES = {
    screen: { name: 'Screen', props: { bg: '#ffffff', dir: 'column', gap: 12, padding: 18, align: 'center', justify: 'start' }, events: [] },
    box: { name: 'Box', props: { dir: 'column', gap: 10, padding: 8, bg: '', radius: 0, align: 'center', justify: 'start', visible: true }, events: [] },
    label: { name: 'Label', props: { text: 'Hello!', size: 22, color: '#14161f', bold: true, align: 'center', visible: true }, events: [] },
    button: { name: 'Button', props: { text: 'Press me', bg: '#0ea5e9', color: '#ffffff', radius: 12, size: 16, enabled: true, visible: true }, events: [['clicked', 'is clicked']] },
    input: { name: 'Input', props: { value: '', placeholder: 'Type here...', visible: true }, events: [['changed', 'changes'], ['submitted', 'is submitted (Enter)']] },
    checkbox: { name: 'Checkbox', props: { text: 'Tick me', checked: false, visible: true }, events: [['toggled', 'is toggled']] },
    slider: { name: 'Slider', props: { value: 50, min: 0, max: 100, visible: true }, events: [['changed', 'changes']] },
    picture: { name: 'Picture', props: { emoji: '🌈', size: 72, visible: true }, events: [] },
    timer: { name: 'Timer', props: { interval: 1000, running: false, repeat: true }, events: [['tick', 'ticks']] }
  };
  const SCHEMA = {
    screen: [['bg', 'Background', 'color'], ['dir', 'Direction', ['column', 'row']], ['gap', 'Gap', 'num'], ['padding', 'Padding', 'num'], ['align', 'Align', ['center', 'start', 'end', 'stretch']], ['justify', 'Justify', ['start', 'center', 'end', 'between']]],
    box: [['dir', 'Direction', ['column', 'row']], ['gap', 'Gap', 'num'], ['padding', 'Padding', 'num'], ['bg', 'Background', 'color'], ['radius', 'Corners', 'num'], ['align', 'Align', ['center', 'start', 'end', 'stretch']], ['justify', 'Justify', ['start', 'center', 'end', 'between']], ['visible', 'Visible', 'bool']],
    label: [['text', 'Text', 'text'], ['size', 'Size', 'num'], ['color', 'Color', 'color'], ['bold', 'Bold', 'bool'], ['align', 'Align', ['left', 'center', 'right']], ['visible', 'Visible', 'bool']],
    button: [['text', 'Text', 'text'], ['bg', 'Color', 'color'], ['color', 'Text color', 'color'], ['radius', 'Corners', 'num'], ['size', 'Size', 'num'], ['enabled', 'Enabled', 'bool'], ['visible', 'Visible', 'bool']],
    input: [['value', 'Value', 'text'], ['placeholder', 'Hint', 'text'], ['visible', 'Visible', 'bool']],
    checkbox: [['text', 'Text', 'text'], ['checked', 'Ticked', 'bool'], ['visible', 'Visible', 'bool']],
    slider: [['value', 'Value', 'num'], ['min', 'Min', 'num'], ['max', 'Max', 'num'], ['visible', 'Visible', 'bool']],
    picture: [['emoji', 'Picture', 'text'], ['size', 'Size', 'num'], ['visible', 'Visible', 'bool']],
    timer: [['interval', 'Every (ms)', 'num'], ['running', 'Running', 'bool'], ['repeat', 'Repeat', 'bool']]
  };
  const METHODS = { timer: ['start', 'stop'], input: ['clear', 'focus'], button: ['click'] };
  // ---------- blocks ----------
  const COLORS = { Events: '#f59e0b', Control: '#f97316', Nodes: '#3b82f6', Signals: '#ec4899', Variables: '#10b981', Operators: '#8b5cf6', Output: '#14b8a6' };
  const OPS = { math: ['+', '-', '*', '/', '%', '^'], cmp: ['=', '!=', '<', '>'], logic: ['and', 'or'] };
  // parts: strings are labels; objects describe an input: { key, kind: node | prop | event | method | text | expr | bool | op | var }
  const SPEC = {
    start: { k: 'hat', cat: 'Events', parts: ['when the app starts'] },
    when: { k: 'hat', cat: 'Events', parts: ['when', { key: 'node', kind: 'node' }, { key: 'event', kind: 'event' }] },
    recv: { k: 'hat', cat: 'Signals', parts: ['when I receive the signal', { key: 'name', kind: 'text', def: 'go' }] },
    set: { k: 'stack', cat: 'Nodes', parts: ['set', { key: 'prop', kind: 'prop' }, 'of', { key: 'node', kind: 'node' }, 'to', { key: 'v', kind: 'expr' }] },
    change: { k: 'stack', cat: 'Nodes', parts: ['change', { key: 'prop', kind: 'prop' }, 'of', { key: 'node', kind: 'node' }, 'by', { key: 'v', kind: 'expr', def: 1 }] },
    show: { k: 'stack', cat: 'Nodes', parts: ['show', { key: 'node', kind: 'node' }] },
    hide: { k: 'stack', cat: 'Nodes', t: 'show', extra: { on: false }, parts: ['hide', { key: 'node', kind: 'node' }] },
    call: { k: 'stack', cat: 'Nodes', parts: ['tell', { key: 'node', kind: 'node' }, 'to', { key: 'method', kind: 'method' }] },
    emit: { k: 'stack', cat: 'Signals', parts: ['send the signal', { key: 'name', kind: 'text', def: 'go' }, 'with', { key: 'v', kind: 'expr' }] },
    setvar: { k: 'stack', cat: 'Variables', parts: ['set variable', { key: 'name', kind: 'text', def: 'score' }, 'to', { key: 'v', kind: 'expr', def: 0 }] },
    chgvar: { k: 'stack', cat: 'Variables', parts: ['change variable', { key: 'name', kind: 'text', def: 'score' }, 'by', { key: 'v', kind: 'expr', def: 1 }] },
    wait: { k: 'stack', cat: 'Control', parts: ['wait', { key: 'v', kind: 'expr', def: 1 }, 'seconds'] },
    repeat: { k: 'c', cat: 'Control', parts: ['repeat', { key: 'v', kind: 'expr', def: 3 }, 'times'] },
    forever: { k: 'c', cat: 'Control', parts: ['forever'] },
    if: { k: 'c', cat: 'Control', els: true, parts: ['if', { key: 'cond', kind: 'bool' }, 'then'] },
    say: { k: 'stack', cat: 'Output', parts: ['say', { key: 'v', kind: 'expr', def: 'Hello!' }] },
    beep: { k: 'stack', cat: 'Output', parts: ['play a beep at', { key: 'v', kind: 'expr', def: 440 }, 'Hz'] },
    get: { k: 'rep', cat: 'Nodes', parts: ['value of', { key: 'prop', kind: 'prop' }, 'of', { key: 'node', kind: 'node' }] },
    var: { k: 'rep', cat: 'Variables', parts: ['variable', { key: 'name', kind: 'text', def: 'score' }] },
    sig: { k: 'rep', cat: 'Signals', parts: ['signal or event value'] },
    math: { k: 'rep', cat: 'Operators', parts: [{ key: 'a', kind: 'expr', def: 0 }, { key: 'op', kind: 'op', ops: 'math' }, { key: 'b', kind: 'expr', def: 0 }] },
    join: { k: 'rep', cat: 'Operators', parts: ['join', { key: 'a', kind: 'expr', def: 'Hello ' }, { key: 'b', kind: 'expr', def: 'world' }] },
    rand: { k: 'rep', cat: 'Operators', parts: ['random', { key: 'a', kind: 'expr', def: 1 }, 'to', { key: 'b', kind: 'expr', def: 10 }] },
    round: { k: 'rep', cat: 'Operators', parts: ['round', { key: 'a', kind: 'expr', def: 0 }] },
    len: { k: 'rep', cat: 'Operators', parts: ['length of', { key: 'a', kind: 'expr', def: '' }] },
    cmp: { k: 'bool', cat: 'Operators', parts: [{ key: 'a', kind: 'expr', def: 0 }, { key: 'op', kind: 'op', ops: 'cmp' }, { key: 'b', kind: 'expr', def: 0 }] },
    logic: { k: 'bool', cat: 'Operators', parts: [{ key: 'a', kind: 'bool' }, { key: 'op', kind: 'op', ops: 'logic' }, { key: 'b', kind: 'bool' }] },
    not: { k: 'bool', cat: 'Operators', parts: ['not', { key: 'a', kind: 'bool' }] }
  };
  const ORDER = ['Events', 'Control', 'Nodes', 'Signals', 'Variables', 'Operators', 'Output'];
  const tOf = (id) => (SPEC[id].t || id);
  function newBlock(id) {
    const sp = SPEC[id], b = Object.assign({ t: tOf(id) }, sp.extra || {});
    if (SPEC[id].k === 'rep' || SPEC[id].k === 'bool') b.r = id;
    sp.parts.forEach((p) => { if (typeof p === 'string') return; if (p.kind === 'node') b[p.key] = 'this'; else if (p.kind === 'expr') b[p.key] = { lit: p.def == null ? '' : p.def }; else if (p.kind === 'bool') b[p.key] = null; else if (p.kind === 'op') b[p.key] = OPS[p.ops][0]; else if (p.kind === 'text') b[p.key] = p.def || ''; else if (p.kind === 'method') b[p.key] = 'start'; else b[p.key] = ''; });
    if (sp.k === 'c') { b.body = []; if (sp.els) b.els = []; }
    return b;
  }
  // a reporter or boolean is stored as { t: <spec id>, ...fields } so the runtime can read x.t
  const repOf = (id) => { const b = newBlock(id); delete b.r; b.t = id; return b; };
  const specOfBlock = (b) => { if (b.t === 'show') return b.on === false ? 'hide' : 'show'; return b.t; };
  // ---------- project ----------
  const nodeOf = (id) => proj.nodes.find((n) => n.id === id);
  const kidsOf = (id) => proj.nodes.filter((n) => n.parent === id);
  function uniqueName(base) { let i = 1, n = base; while (proj.nodes.some((x) => x.name === n)) { i++; n = base + i; } return n; }
  function addNode(type, parent) {
    const n = { id: 'n' + (uidN++), type, name: uniqueName(TYPES[type].name), parent: parent, props: clone(TYPES[type].props), script: [] };
    proj.nodes.push(n); sel = n.id; return n;
  }
  function blank() { uidN = 1; const p = { name: 'My app', vars: {}, nodes: [] }; proj = p; const s = { id: 'n' + (uidN++), type: 'screen', name: 'Screen', parent: null, props: clone(TYPES.screen.props), script: [] }; p.nodes.push(s); sel = s.id; return p; }
  function load(p) { proj = clone(p); uidN = 1 + Math.max(0, ...proj.nodes.map((n) => parseInt(n.id.slice(1), 10) || 0)); sel = proj.nodes[0].id; $('pname').value = proj.name || 'My app'; stopRun(); renderAll(); }
  const store = () => { try { localStorage.setItem('omicron_app_v1', JSON.stringify(proj)); } catch (e) { } };
  // ---------- the left list and the right inspector ----------
  function drawNodes() {
    const box = $('nodes'); box.textContent = ''; box.appendChild(el('h3', '', 'Add a node'));
    const add = el('div', 'addrow');
    Object.keys(TYPES).filter((k) => k !== 'screen').forEach((k) => { const b = el('button', '', TYPES[k].name); b.type = 'button'; b.addEventListener('click', () => { const s = nodeOf(sel), parent = s && (s.type === 'screen' || s.type === 'box') ? s.id : (s ? s.parent : proj.nodes[0].id); addNode(k, parent || proj.nodes[0].id); changed(); }); add.appendChild(b); });
    box.appendChild(add); box.appendChild(el('h3', '', 'Nodes'));
    const walk = (id, depth) => kidsOf(id).forEach((n) => row(n, depth) || walk(n.id, depth + 1));
    const row = (n, depth) => { const r = el('div', 'nrow' + (n.id === sel ? ' on' : '')); r.style.marginLeft = depth * 14 + 'px'; r.appendChild(el('span', '', esc(n.name))); r.appendChild(el('span', 't', TYPES[n.type].name)); if (n.type !== 'screen') { const x = el('button', 'x', '×'); x.type = 'button'; x.title = 'Delete'; x.addEventListener('click', (e) => { e.stopPropagation(); delNode(n.id); }); r.appendChild(x); } r.addEventListener('click', () => { sel = n.id; renderAll(false); }); box.appendChild(r); return false; };
    const root = proj.nodes[0]; row(root, 0); walk(root.id, 1);
  }
  function delNode(id) { const gone = new Set([id]); let more = true; while (more) { more = false; proj.nodes.forEach((n) => { if (!gone.has(n.id) && gone.has(n.parent)) { gone.add(n.id); more = true; } }); } proj.nodes = proj.nodes.filter((n) => !gone.has(n.id)); if (gone.has(sel)) sel = proj.nodes[0].id; changed(); }
  function drawInspect() {
    const box = $('inspect'); box.textContent = ''; const n = nodeOf(sel); if (!n) return;
    box.appendChild(el('h3', '', TYPES[n.type].name + ' properties'));
    const f0 = el('div', 'fld', '<label>Name</label>'); const ni = el('input'); ni.value = n.name; ni.addEventListener('change', () => { const v = ni.value.trim().replace(/\s+/g, '_') || n.name; n.name = proj.nodes.some((x) => x !== n && x.name === v) ? uniqueName(v) : v; changed(); }); f0.appendChild(ni); box.appendChild(f0);
    SCHEMA[n.type].forEach(([key, label, kind]) => {
      const f = el('div', 'fld', '<label>' + label + '</label>'); let inp;
      if (Array.isArray(kind)) { inp = el('select'); kind.forEach((o) => { const op = el('option', '', o); op.value = o; if (n.props[key] === o) op.selected = true; inp.appendChild(op); }); inp.addEventListener('change', () => { n.props[key] = inp.value; changed(false); }); }
      else if (kind === 'bool') { inp = el('input'); inp.type = 'checkbox'; inp.checked = n.props[key] !== false && !!n.props[key]; inp.addEventListener('change', () => { n.props[key] = inp.checked; changed(false); }); }
      else if (kind === 'color') { inp = el('input'); inp.type = 'color'; inp.value = /^#[0-9a-f]{6}$/i.test(n.props[key] || '') ? n.props[key] : '#ffffff'; inp.addEventListener('input', () => { n.props[key] = inp.value; changed(false); }); }
      else if (kind === 'num') { inp = el('input'); inp.type = 'number'; inp.value = n.props[key]; inp.addEventListener('input', () => { n.props[key] = parseFloat(inp.value) || 0; changed(false); }); }
      else { inp = el('input'); inp.value = n.props[key] == null ? '' : n.props[key]; inp.addEventListener('input', () => { n.props[key] = inp.value; changed(false); }); }
      f.appendChild(inp); box.appendChild(f);
    });
    const ev = TYPES[n.type].events; box.appendChild(el('h3', '', 'Talks to the others'));
    box.appendChild(el('p', '', '<span style="color:var(--dim);line-height:1.5">' + (ev.length ? 'This node can start scripts when it <b>' + ev.map((e) => e[1]).join('</b> or <b>') + '</b>. ' : '') + 'Any node\'s script can change this node\'s properties, tell it what to do, or send a signal that other nodes listen for.</span>'));
  }
  // ---------- the block editor ----------
  function nodeOptions(owner) { return [['this', 'this node']].concat(proj.nodes.map((n) => [n.id, n.name])); }
  function typeFor(ref, owner) { const n = nodeOf(ref === 'this' ? owner : ref); return n ? n.type : 'label'; }
  function renderInput(p, b, owner, redo) {
    if (p.kind === 'node') { const s = el('select'); nodeOptions(owner).forEach(([v, l]) => { const o = el('option', '', esc(l)); o.value = v; if (b[p.key] === v) o.selected = true; s.appendChild(o); }); s.addEventListener('change', () => { b[p.key] = s.value; redo(); }); return s; }
    if (p.kind === 'prop') { const type = typeFor(b.node, owner), list = SCHEMA[type].map((x) => x[0]); const s = el('select'); list.forEach((v) => { const o = el('option', '', v); o.value = v; s.appendChild(o); }); if (!list.includes(b[p.key])) b[p.key] = list[0]; s.value = b[p.key]; s.addEventListener('change', () => { b[p.key] = s.value; touch(); }); return s; }
    if (p.kind === 'event') { const type = typeFor(b.node, owner), list = TYPES[type].events; const s = el('select'); if (!list.length) s.appendChild(el('option', '', '(no events)')); list.forEach(([v, l]) => { const o = el('option', '', l); o.value = v; s.appendChild(o); }); if (!list.some((x) => x[0] === b[p.key])) b[p.key] = list[0] ? list[0][0] : ''; s.value = b[p.key]; s.addEventListener('change', () => { b[p.key] = s.value; touch(); }); return s; }
    if (p.kind === 'method') { const type = typeFor(b.node, owner), list = METHODS[type] || ['click']; const s = el('select'); list.forEach((v) => { const o = el('option', '', v); o.value = v; s.appendChild(o); }); if (!list.includes(b[p.key])) b[p.key] = list[0]; s.value = b[p.key]; s.addEventListener('change', () => { b[p.key] = s.value; touch(); }); return s; }
    if (p.kind === 'op') { const s = el('select'); OPS[p.ops].forEach((v) => { const o = el('option', '', v); o.value = v; s.appendChild(o); }); s.value = b[p.key]; s.addEventListener('change', () => { b[p.key] = s.value; touch(); }); return s; }
    if (p.kind === 'text') { const w = el('span', 'slot'), i = el('input'); i.value = b[p.key]; i.addEventListener('input', () => { b[p.key] = i.value; touch(); }); w.appendChild(i); return w; }
    // expr and bool slots: a typed value, or a reporter dropped in
    const w = el('span', 'slot' + (p.kind === 'bool' ? ' bool' : '')); w.__set = (v) => { b[p.key] = v; redo(); }; w.dataset.kind = p.kind;
    const v = b[p.key];
    if (v && v.t && v.t !== 'lit') w.appendChild(renderRep(v, owner, redo, (nv) => { b[p.key] = nv; redo(); }));
    else if (p.kind === 'expr') { const i = el('input'); i.value = v && v.lit != null ? v.lit : ''; i.addEventListener('input', () => { b[p.key] = { lit: i.value }; touch(); }); w.appendChild(i); }
    return w;
  }
  function renderRep(x, owner, redo, setSelf) {
    const sp = SPEC[x.t]; const r = el('span', 'rep' + (sp.k === 'bool' ? ' bool' : '')); r.style.setProperty('--c', COLORS[sp.cat]);
    sp.parts.forEach((p) => { if (typeof p === 'string') r.appendChild(el('span', '', p)); else r.appendChild(renderInput(p, x, owner, redo)); });
    r.__rep = { x: x, set: setSelf }; return r;
  }
  function renderBlock(b, list, i, owner, redo) {
    const id = specOfBlock(b), sp = SPEC[id], cls = 'blk' + (sp.k === 'hat' ? ' hat' : '') + (sp.k === 'c' ? ' cblk' : '');
    const e = el('div', cls); e.style.setProperty('--c', COLORS[sp.cat]); e.__blk = { list: list, i: i, b: b };
    const head = sp.k === 'c' ? el('div', 'head') : e;
    sp.parts.forEach((p) => { if (typeof p === 'string') head.appendChild(el('span', '', p)); else head.appendChild(renderInput(p, b, owner, redo)); });
    if (sp.k === 'c') {
      e.appendChild(head); e.appendChild(renderBody(b.body, owner, redo));
      if (sp.els) { e.appendChild(el('div', 'head', 'otherwise')); e.appendChild(renderBody(b.els, owner, redo)); }
      e.appendChild(el('div', 'foot'));
    }
    return e;
  }
  function renderBody(arr, owner, redo) { const c = el('div', 'cbody' + (arr.length ? '' : ' empty')); c.__list = arr; arr.forEach((b, i) => c.appendChild(renderBlock(b, arr, i, owner, redo))); return c; }
  function drawScript() {
    const cv = $('canvas-in'); cv.textContent = ''; const n = nodeOf(sel); $('empty').style.display = n && n.script.length ? 'none' : '';
    if (!n) return;
    n.script.forEach((st) => {
      const s = el('div', 'stack'); s.style.left = st.x + 'px'; s.style.top = st.y + 'px'; s.__stack = st;
      st.blocks.forEach((b, i) => s.appendChild(renderBlock(b, st.blocks, i, n.id, drawScript)));
      cv.appendChild(s);
    });
  }
  function drawPalette() {
    const p = $('palette'); p.textContent = '';
    ORDER.forEach((cat) => {
      p.appendChild(el('h3', '', cat));
      Object.keys(SPEC).filter((k) => SPEC[k].cat === cat).forEach((k) => {
        const w = el('div', 'pal-blk'), sp = SPEC[k], owner = sel;
        if (sp.k === 'rep' || sp.k === 'bool') { const x = repOf(k); const r = renderRep(x, owner, () => {}, () => {}); r.__pal = { make: () => repOf(k) }; w.appendChild(r); }
        else { const b = newBlock(k), e = renderBlock(b, [b], 0, owner, () => {}); e.__pal = { make: () => newBlock(k) }; w.appendChild(e); }
        p.appendChild(w);
      });
    });
  }
  // ---------- dragging blocks ----------
  let drag = null;
  document.addEventListener('pointerdown', (e) => {
    if (e.button !== 0 || running || /^(INPUT|SELECT|OPTION)$/.test(e.target.tagName)) return;
    const palBlk = e.target.closest('#palette .blk, #palette .rep'), blk = e.target.closest('#canvas .blk, #canvas .rep');
    const src = palBlk || blk; if (!src) return;
    e.preventDefault();
    let item = null, kind = 'stack';
    const rep = e.target.closest('.rep');
    if (palBlk) { const pal = (palBlk.closest('.pal-blk') || palBlk).firstChild; const o = pal.__pal; if (!o) return; item = o.make(); kind = pal.classList.contains('rep') ? 'rep' : 'stack'; item = kind === 'rep' ? [item] : [item]; }
    else if (rep && rep.__rep) { kind = 'rep'; const r = rep.__rep; item = [r.x]; r.set({ lit: '' }); }
    else { const bb = src.__blk; if (!bb) return; kind = 'stack'; item = bb.list.splice(bb.i); touch(); drawScript(); if (!bb.list.length && bb.list === (nodeOf(sel).script.find((s) => s.blocks === bb.list) || {}).blocks) nodeOf(sel).script = nodeOf(sel).script.filter((s) => s.blocks.length); }
    const g = el('div', 'ghost'); const n = nodeOf(sel);
    if (kind === 'rep') g.appendChild(renderRep(item[0], n.id, () => {}, () => {})); else { const wrap = el('div', 'stack'); wrap.style.position = 'static'; item.forEach((b, i) => wrap.appendChild(renderBlock(b, item, i, n.id, () => {}))); g.appendChild(wrap); }
    document.body.appendChild(g);
    drag = { item: item, kind: kind, g: g, ox: 14, oy: 14 }; moveGhost(e);
  });
  function moveGhost(e) { drag.g.style.left = e.clientX - drag.ox + 'px'; drag.g.style.top = e.clientY - drag.oy + 'px'; [...document.querySelectorAll('.drop-on')].forEach((x) => x.classList.remove('drop-on')); const t = target(e); if (t && t.mark) t.mark.classList.add('drop-on'); drag.t = t; }
  function target(e) {
    const stack = document.elementsFromPoint(e.clientX, e.clientY).filter((x) => !drag.g.contains(x));
    if (drag.kind === 'rep') { const slot = stack.find((x) => x.classList && x.classList.contains('slot') && x.__set); return slot ? { slot: slot, mark: slot } : null; }
    if (stack.some((x) => x.id === 'palette')) return { del: true };
    const first = SPEC[specOfBlock(drag.item[0])];
    const cb = stack.find((x) => x.classList && x.classList.contains('cbody'));
    const blk = stack.find((x) => x.__blk);
    if (blk && !first.k.includes('hat')) { const r = blk.getBoundingClientRect(), bb = blk.__blk; const inner = cb && cb.contains(blk) ? null : null; if (SPEC[specOfBlock(bb.b)].k === 'hat' || e.clientY > r.top + r.height / 2) return { list: bb.list, i: bb.i + 1, mark: blk }; return { list: bb.list, i: bb.i, mark: blk }; }
    if (cb && cb.__list && !first.k.includes('hat')) return { list: cb.__list, i: cb.__list.length, mark: cb };
    if (stack.some((x) => x.id === 'canvas' || x.id === 'canvas-in')) { const r = $('canvas-in').getBoundingClientRect(); return { free: { x: Math.max(8, e.clientX - r.left - 14), y: Math.max(8, e.clientY - r.top - 14) } }; }
    return null;
  }
  document.addEventListener('pointermove', (e) => { if (drag) moveGhost(e); });
  document.addEventListener('pointerup', (e) => {
    if (!drag) return; const d = drag, t = target(e) || d.t; drag = null; d.g.remove(); [...document.querySelectorAll('.drop-on')].forEach((x) => x.classList.remove('drop-on'));
    const n = nodeOf(sel); if (!n || !t || t.del) { drawScript(); touch(); return; }
    if (d.kind === 'rep') { if (t.slot) t.slot.__set(d.item[0]); else drawScript(); }
    else if (t.list) { t.list.splice(t.i, 0, ...d.item); }
    else if (t.free) { n.script.push({ x: t.free.x, y: t.free.y, blocks: d.item }); }
    n.script = n.script.filter((s) => s.blocks.length); drawScript(); touch();
  });
  // ---------- the screen, running, samples, files ----------
  function drawScreen() {
    const scr = $('screen'); if (rt) { rt.stop(); rt = null; }
    scr.className = running ? '' : 'design'; scr.style.background = ''; const p = clone(proj);
    rt = OmiRT(p, scr, { design: !running, say: say, error: (e) => say('Oops: ' + e.message) });
    const root = nodeOf(proj.nodes[0].id); const s = scr.querySelector('.rt-box'); if (s) { s.style.height = '100%'; s.style.background = (root.props.bg || '#fff'); }
    if (!running) { const sn = scr.querySelector('[data-nid="' + sel + '"]'); if (sn) sn.classList.add('sel'); }
  }
  $('screen').addEventListener('click', (e) => { if (running) return; const t = e.target.closest('[data-nid]'); if (t) { sel = t.dataset.nid; renderAll(false); } });
  let toastT = 0; function say(m) { const t = $('toast'); t.textContent = m; t.classList.add('on'); clearTimeout(toastT); toastT = setTimeout(() => t.classList.remove('on'), 2500); }
  function startRun() { running = true; $('run').textContent = 'Stop'; $('run').classList.add('run'); drawScreen(); }
  function stopRun() { if (!running && !rt) return; running = false; $('run').textContent = 'Run'; $('run').classList.remove('run'); drawScreen(); }
  $('run').addEventListener('click', () => (running ? stopRun() : startRun()));
  function touch() { store(); }
  function changed(full) { store(); if (running) stopRun(); else drawScreen(); drawNodes(); drawInspect(); if (full !== false) { drawPalette(); drawScript(); } }
  function renderAll(pal) { drawNodes(); drawInspect(); drawScreen(); if (pal !== false) drawPalette(); else drawPalette(); drawScript(); }
  $('pname').addEventListener('input', (e) => { proj.name = e.target.value; store(); });
  $('new').addEventListener('click', () => { if (confirm('Start a new app? The one you have now stays saved only if you download it.')) { blank(); renderAll(); store(); } });
  $('save').addEventListener('click', () => { const b = new Blob([JSON.stringify(proj, null, 1)], { type: 'application/json' }); dl(b, (proj.name || 'app').replace(/[^\w -]+/g, '') + '.omiapp.json'); });
  $('open').addEventListener('click', () => $('file').click());
  $('file').addEventListener('change', (e) => { const f = e.target.files[0]; if (!f) return; const r = new FileReader(); r.onload = () => { try { const o = JSON.parse(r.result); if (!o.nodes || !o.nodes.length) throw 0; load(o); store(); } catch (x) { say('That file is not an app from the builder.'); } }; r.readAsText(f); e.target.value = ''; });
  function dl(blob, name) { const a = el('a'); a.href = URL.createObjectURL(blob); a.download = name; document.body.appendChild(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 1500); }
  $('export').addEventListener('click', () => {
    const css = Array.from(document.styleSheets).map((s) => { try { return Array.from(s.cssRules).map((r) => r.cssText).filter((t) => /^\.rt-|^body\b/.test(t)).join('\n'); } catch (e) { return ''; } }).join('\n');
    const html = '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>' + esc(proj.name) + '</title><style>html,body{margin:0;height:100%;font:500 16px system-ui,sans-serif;color:#14161f}#app{height:100%;overflow:auto}' + css.replace(/body\s*\{[^}]*\}/g, '') + '</style></head><body><div id="app"></div><script>const PROJECT = ' + JSON.stringify(proj).replace(/</g, '\\u003c') + ';\n' + window.OmiRT.toString() + '\nconst root = document.getElementById("app"); RT(PROJECT, root, {}); const s = root.querySelector(".rt-box"); if (s) { s.style.minHeight = "100%"; }<\/script></body></html>';
    dl(new Blob([html], { type: 'text/html' }), (proj.name || 'app').replace(/[^\w -]+/g, '') + '.html');
  });
  // samples: three little apps that show the nodes talking to each other
  const S = (id, type, name, parent, props, script) => ({ id: id, type: type, name: name, parent: parent, props: Object.assign(clone(TYPES[type].props), props || {}), script: script || [] });
  const hat = (t, o) => Object.assign({ t: t }, o);
  const SAMPLES = {
    'Counter': () => ({ name: 'Counter', vars: {}, nodes: [S('n1', 'screen', 'Screen', null, { justify: 'center' }), S('n2', 'label', 'Count', 'n1', { text: '0', size: 72 }), S('n3', 'box', 'Row', 'n1', { dir: 'row', gap: 12 }),
      S('n4', 'button', 'Plus', 'n3', { text: '+1' }, [{ x: 20, y: 20, blocks: [hat('when', { node: 'this', event: 'clicked' }), { t: 'change', node: 'n2', prop: 'text', v: { lit: 1 } }] }]),
      S('n5', 'button', 'Reset', 'n3', { text: 'Reset', bg: '#64748b' }, [{ x: 20, y: 20, blocks: [hat('when', { node: 'this', event: 'clicked' }), { t: 'set', node: 'n2', prop: 'text', v: { lit: 0 } }] }])] }),
    'Greeter': () => ({ name: 'Greeter', vars: {}, nodes: [S('n1', 'screen', 'Screen', null, { justify: 'center' }), S('n2', 'picture', 'Wave', 'n1', { emoji: '👋' }), S('n3', 'input', 'Name', 'n1', { placeholder: 'Your name' }), S('n4', 'button', 'Go', 'n1', { text: 'Say hello' }, [{ x: 20, y: 20, blocks: [hat('when', { node: 'this', event: 'clicked' }), { t: 'set', node: 'n5', prop: 'text', v: { t: 'join', a: { lit: 'Hello, ' }, b: { t: 'get', node: 'n3', prop: 'value' } } }, { t: 'emit', name: 'greeted', v: { lit: '' } }] }]), S('n5', 'label', 'Greeting', 'n1', { text: '' }, [{ x: 20, y: 20, blocks: [hat('recv', { name: 'greeted' }), { t: 'beep', v: { lit: 660 } }] }])] }),
    'Traffic light': () => ({ name: 'Traffic light', vars: { step: 0 }, nodes: [S('n1', 'screen', 'Screen', null, { justify: 'center', bg: '#14161f' }), S('n2', 'label', 'Light', 'n1', { text: 'STOP', size: 54, color: '#ef4444' }), S('n3', 'timer', 'Clock', 'n1', { interval: 1500, running: true }, [{ x: 20, y: 20, blocks: [hat('when', { node: 'this', event: 'tick' }), { t: 'chgvar', name: 'step', v: { lit: 1 } }, { t: 'if', cond: { t: 'cmp', op: '>', a: { t: 'var', name: 'step' }, b: { lit: 2 } }, body: [{ t: 'setvar', name: 'step', v: { lit: 0 } }], els: [] }, { t: 'emit', name: 'light', v: { t: 'var', name: 'step' } }] }]),
      S('n4', 'label', 'Message', 'n1', { text: '', color: '#cbd5e1', size: 18 }, [{ x: 20, y: 20, blocks: [hat('recv', { name: 'light' }), { t: 'if', cond: { t: 'cmp', op: '=', a: { t: 'sig' }, b: { lit: 0 } }, body: [{ t: 'set', node: 'n2', prop: 'text', v: { lit: 'STOP' } }, { t: 'set', node: 'n2', prop: 'color', v: { lit: '#ef4444' } }], els: [{ t: 'if', cond: { t: 'cmp', op: '=', a: { t: 'sig' }, b: { lit: 1 } }, body: [{ t: 'set', node: 'n2', prop: 'text', v: { lit: 'READY' } }, { t: 'set', node: 'n2', prop: 'color', v: { lit: '#f59e0b' } }], els: [{ t: 'set', node: 'n2', prop: 'text', v: { lit: 'GO' } }, { t: 'set', node: 'n2', prop: 'color', v: { lit: '#10b981' } }] }] }, { t: 'set', node: 'this', prop: 'text', v: { t: 'join', a: { lit: 'step ' }, b: { t: 'sig' } } }] }])] })
  };
  Object.keys(SAMPLES).forEach((k) => { const o = el('option', '', k); o.value = k; $('samples').appendChild(o); });
  $('samples').addEventListener('change', (e) => { const f = SAMPLES[e.target.value]; if (f) { load(f()); store(); } e.target.value = ''; });
  window.OmiBuilder = { project: () => proj, load: load, blank: blank, SAMPLES: SAMPLES, run: startRun, stop: stopRun, select: (id) => { sel = id; renderAll(); } };
  let saved = null; try { saved = JSON.parse(localStorage.getItem('omicron_app_v1') || 'null'); } catch (e) { }
  if (saved && saved.nodes && saved.nodes.length) load(saved); else { load(SAMPLES.Counter()); }
})();
