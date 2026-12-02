/* Omicron App Builder: the runtime. RT(project, rootElement, options) draws the nodes of an app and runs their block scripts. It is self-contained on purpose
   (no outside names), because the editor's preview and the downloaded HTML file both run exactly this function. */
function RT(P, root, opt) {
  'use strict';
  opt = opt || {};
  const NODES = {}, state = {}, els = {}, vars = JSON.parse(JSON.stringify(P.vars || {})), timers = {}, stacks = [];
  P.nodes.forEach((n) => { NODES[n.id] = n; state[n.id] = JSON.parse(JSON.stringify(n.props || {})); });
  let alive = true, sigVal = null;
  const ROOT = P.nodes.find((n) => n.type === 'screen') || P.nodes[0];
  const num = (v) => { const x = parseFloat(v); return isFinite(x) ? x : 0; };
  const txt = (v) => (v == null ? '' : String(v));
  const idOf = (ref, owner) => (ref === 'this' || ref == null ? owner : ref);
  // ---------- drawing ----------
  const mk = (tag, cls) => { const e = document.createElement(tag); if (cls) e.className = cls; return e; };
  function build(n, parentEl) {
    let e;
    const t = n.type;
    if (t === 'screen' || t === 'box') e = mk('div', 'rt-box');
    else if (t === 'label') e = mk('div', 'rt-label');
    else if (t === 'button') { e = mk('button', 'rt-button'); e.type = 'button'; e.addEventListener('click', () => emit(n.id, 'clicked')); }
    else if (t === 'input') { e = mk('input', 'rt-input'); e.addEventListener('input', () => { state[n.id].value = e.value; emit(n.id, 'changed', e.value); }); e.addEventListener('keydown', (k) => { if (k.key === 'Enter') emit(n.id, 'submitted', e.value); }); }
    else if (t === 'checkbox') { e = mk('label', 'rt-check'); const c = mk('input'); c.type = 'checkbox'; const s = mk('span'); e.append(c, s); c.addEventListener('change', () => { state[n.id].checked = c.checked; emit(n.id, 'toggled', c.checked); }); }
    else if (t === 'slider') { e = mk('input', 'rt-slider'); e.type = 'range'; e.addEventListener('input', () => { state[n.id].value = num(e.value); emit(n.id, 'changed', num(e.value)); }); }
    else if (t === 'picture') { e = mk('div', 'rt-picture'); }
    else e = null;          // a timer is not drawn
    els[n.id] = e;
    if (e) { e.dataset.nid = n.id; (parentEl || root).appendChild(e); }
    return e;
  }
  function paint(id) {
    const n = NODES[id], p = state[id], e = els[id]; if (!e) return;
    e.style.display = p.visible === false ? 'none' : '';
    const t = n.type;
    if (t === 'screen' || t === 'box') { e.style.flexDirection = p.dir === 'row' ? 'row' : 'column'; e.style.gap = num(p.gap) + 'px'; e.style.padding = num(p.padding) + 'px'; e.style.background = p.bg || 'transparent'; e.style.borderRadius = num(p.radius) + 'px'; e.style.alignItems = p.align === 'start' ? 'flex-start' : p.align === 'end' ? 'flex-end' : p.align === 'stretch' ? 'stretch' : 'center'; e.style.justifyContent = p.justify === 'center' ? 'center' : p.justify === 'end' ? 'flex-end' : p.justify === 'between' ? 'space-between' : 'flex-start'; if (t === 'screen') { e.style.minHeight = '100%'; } }
    else if (t === 'label') { e.textContent = txt(p.text); e.style.fontSize = num(p.size) + 'px'; e.style.color = p.color || ''; e.style.fontWeight = p.bold ? 800 : 500; e.style.textAlign = p.align || 'center'; }
    else if (t === 'button') { e.textContent = txt(p.text); e.style.background = p.bg || ''; e.style.color = p.color || ''; e.style.borderRadius = num(p.radius) + 'px'; e.disabled = p.enabled === false; e.style.fontSize = num(p.size || 16) + 'px'; }
    else if (t === 'input') { e.placeholder = txt(p.placeholder); if (e.value !== txt(p.value)) e.value = txt(p.value); }
    else if (t === 'checkbox') { e.lastChild.textContent = txt(p.text); e.firstChild.checked = !!p.checked; }
    else if (t === 'slider') { e.min = num(p.min); e.max = num(p.max == null ? 100 : p.max); e.value = num(p.value); }
    else if (t === 'picture') { e.textContent = txt(p.emoji); e.style.fontSize = num(p.size || 64) + 'px'; }
  }
  const kids = (id) => P.nodes.filter((n) => n.parent === id);
  function buildTree(n, parentEl) { build(n, parentEl); paint(n.id); kids(n.id).forEach((k) => buildTree(k, els[n.id] || parentEl)); }
  // ---------- running scripts ----------
  P.nodes.forEach((n) => (n.script || []).forEach((st) => { if (st.blocks && st.blocks[0]) stacks.push({ owner: n.id, blocks: st.blocks }); }));
  const sleep = (ms) => new Promise((ok) => setTimeout(ok, ms));
  function ev(x, ctx) {
    if (x == null) return '';
    if (x.t === 'lit' || x.lit !== undefined) return x.lit !== undefined ? x.lit : x.v;
    switch (x.t) {
      case 'get': return (state[idOf(x.node, ctx.owner)] || {})[x.prop];
      case 'var': return vars[x.name];
      case 'sig': return ctx.sig;
      case 'math': { const a = num(ev(x.a, ctx)), b = num(ev(x.b, ctx)); return x.op === '+' ? a + b : x.op === '-' ? a - b : x.op === '*' ? a * b : x.op === '/' ? (b ? a / b : 0) : x.op === '%' ? (b ? a % b : 0) : Math.pow(a, b); }
      case 'join': return txt(ev(x.a, ctx)) + txt(ev(x.b, ctx));
      case 'rand': { const a = num(ev(x.a, ctx)), b = num(ev(x.b, ctx)), lo = Math.min(a, b), hi = Math.max(a, b); return Math.floor(lo + Math.random() * (hi - lo + 1)); }
      case 'round': return Math.round(num(ev(x.a, ctx)));
      case 'cmp': { const a = ev(x.a, ctx), b = ev(x.b, ctx); return x.op === '=' ? (txt(a) === txt(b) || (isFinite(parseFloat(a)) && num(a) === num(b))) : x.op === '<' ? num(a) < num(b) : x.op === '>' ? num(a) > num(b) : txt(a) !== txt(b); }
      case 'logic': return x.op === 'and' ? !!ev(x.a, ctx) && !!ev(x.b, ctx) : !!ev(x.a, ctx) || !!ev(x.b, ctx);
      case 'not': return !ev(x.a, ctx);
      case 'len': return txt(ev(x.a, ctx)).length;
    }
    return '';
  }
  function setProp(id, prop, v) { const p = state[id]; if (!p) return; p[prop] = v; paint(id); if (prop === 'running' && NODES[id].type === 'timer') timerSet(id); }
  function timerSet(id) { clearInterval(timers[id]); delete timers[id]; const p = state[id]; if (p.running) timers[id] = setInterval(() => { if (!alive) return; emit(id, 'tick'); if (p.repeat === false) { p.running = false; timerSet(id); } }, Math.max(20, num(p.interval) || 1000)); }
  function beep(f) { try { const A = window.AudioContext || window.webkitAudioContext, a = new A(), o = a.createOscillator(), g = a.createGain(); o.frequency.value = num(f) || 440; g.gain.value = 0.08; o.connect(g); g.connect(a.destination); o.start(); setTimeout(() => { o.stop(); a.close(); }, 180); } catch (e) {} }
  async function run(blocks, ctx) {
    for (const b of blocks) {
      if (!alive) return;
      switch (b.t) {
        case 'set': setProp(idOf(b.node, ctx.owner), b.prop, ev(b.v, ctx)); break;
        case 'change': { const id = idOf(b.node, ctx.owner); setProp(id, b.prop, num((state[id] || {})[b.prop]) + num(ev(b.v, ctx))); break; }
        case 'show': setProp(idOf(b.node, ctx.owner), 'visible', b.on !== false); break;
        case 'call': { const id = idOf(b.node, ctx.owner), n = NODES[id]; if (!n) break; if (b.method === 'start') setProp(id, 'running', true); else if (b.method === 'stop') setProp(id, 'running', false); else if (b.method === 'clear') setProp(id, 'value', ''); else if (b.method === 'focus' && els[id]) els[id].focus(); else if (b.method === 'click') emit(id, 'clicked'); break; }
        case 'emit': emitSignal(txt(b.name), ev(b.v, ctx)); break;
        case 'setvar': vars[b.name] = ev(b.v, ctx); if (opt.onVar) opt.onVar(vars); break;
        case 'chgvar': vars[b.name] = num(vars[b.name]) + num(ev(b.v, ctx)); if (opt.onVar) opt.onVar(vars); break;
        case 'wait': await sleep(Math.max(0, num(ev(b.v, ctx))) * 1000); break;
        case 'repeat': { const n = Math.min(10000, Math.max(0, Math.floor(num(ev(b.v, ctx))))); for (let i = 0; i < n && alive; i++) { await run(b.body || [], ctx); await sleep(0); } break; }
        case 'forever': while (alive) { await run(b.body || [], ctx); await sleep(16); } break;
        case 'if': if (ev(b.cond, ctx)) await run(b.body || [], ctx); else await run(b.els || [], ctx); break;
        case 'say': { const m = txt(ev(b.v, ctx)); if (opt.say) opt.say(m); else alert(m); break; }
        case 'beep': beep(ev(b.v, ctx)); break;
        case 'stop': return;
      }
    }
  }
  function fire(pred, sig) { stacks.forEach((st) => { const h = st.blocks[0]; if (pred(h, st)) run(st.blocks.slice(1), { owner: st.owner, sig: sig }).catch((e) => opt.error && opt.error(e)); }); }
  function emit(id, event, val) { if (opt.design) return; fire((h, st) => h.t === 'when' && idOf(h.node, st.owner) === id && h.event === event, val); }
  function emitSignal(name, val) { fire((h) => h.t === 'recv' && txt(h.name) === name, val); }
  // ---------- go ----------
  root.textContent = '';
  if (ROOT) { buildTree(ROOT, root); }
  if (!opt.design) { P.nodes.filter((n) => n.type === 'timer').forEach((n) => { if (state[n.id].running) timerSet(n.id); }); fire((h) => h.t === 'start'); }
  return { stop: () => { alive = false; Object.keys(timers).forEach((k) => clearInterval(timers[k])); }, vars: () => vars, state: () => state, els: els };
}
if (typeof window !== 'undefined') window.OmiRT = RT;
