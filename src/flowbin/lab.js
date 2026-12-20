/* Radii Lab (Unlicense / CC0): create, train and use your own small AI in the browser. Training runs in lab-worker.js. Models live in IndexedDB. */
(function () {
  'use strict';
  const $ = (id) => document.getElementById(id);
  const SIZES = { tiny: ['Tiny', 'about 20k numbers, learns in seconds, best for short phrases'], small: ['Small', 'about 100k numbers, a good start (about a minute)'], medium: ['Medium', 'about 300k numbers, remembers more, slower to train'] };
  let size = 'small', current = null, worker = null, busy = false, corpus = '', sents = [], mode = 'write', genId = 0;
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  /* ---------- storage ---------- */
  const DB = () => new Promise((ok, no) => { const r = indexedDB.open('radii-lab', 1); r.onupgradeneeded = () => r.result.createObjectStore('models', { keyPath: 'id' }); r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
  const tx = async (mode_, fn) => { const db = await DB(); return new Promise((ok, no) => { const t = db.transaction('models', mode_), s = t.objectStore('models'); const r = fn(s); t.oncomplete = () => ok(r && r.result); t.onerror = () => no(t.error); }); };
  const all = () => tx('readonly', (s) => s.getAll()); const put = (m) => tx('readwrite', (s) => s.put(m)); const rem = (id) => tx('readwrite', (s) => s.delete(id));
  /* ---------- text ---------- */
  const tokensOf = (t) => (String(t).toLowerCase().match(/[a-z0-9À-ɏ]+(?:['’\-][a-z0-9À-ɏ]+)*/g) || []);
  function sentencesOf(text) { const out = []; String(text).replace(/\r/g, '').split(/\n+/).forEach((p) => p.split(/(?<=[.!?])\s+/).forEach((s) => { s = s.trim().replace(/\s+/g, ' '); if (s.split(' ').length >= 4 && s.length < 400) out.push(s); })); return out.slice(0, 4000); }
  function clean(t) { return String(t).replace(/```[\s\S]*?```/g, ' ').replace(/#[A-Z]{1,2}#([^#\n]*)#/g, '$1').replace(/^#{1,6}\s+/gm, '').replace(/[*_`>]/g, '').replace(/\[([^\]]+)\]\([^)]+\)/g, '$1'); }
  function stats() { const t = tokensOf($('data').value), v = new Set(t); $('stats').innerHTML = '<span><b>' + t.length.toLocaleString() + '</b> words</span><span><b>' + v.size.toLocaleString() + '</b> different</span><span>' + (t.length < 300 ? 'add more text for a better AI' : t.length < 3000 ? 'a good start' : 'plenty to learn from') + '</span>'; }
  /* ---------- the worker ---------- */
  function startWorker() { if (worker) return worker; worker = new Worker('lab-worker.js?v=20261219m'); worker.onmessage = onMsg; worker.onerror = (e) => { $('err').textContent = 'The worker stopped: ' + (e.message || 'unknown'); busy = false; ui(); }; return worker; }
  let pending = {};
  function onMsg(ev) {
    const m = ev.data;
    if (m.t === 'prog') { $('pbar').style.width = Math.round(m.pct * 100) + '%'; $('pmsg').textContent = 'Pass ' + m.epoch + ' of ' + m.epochs + ', error ' + m.loss.toFixed(2) + (m.sample ? '. It says: "' + m.sample + '"' : ''); if (m.epochDone) { chartPush(m.loss); } }
    else if (m.t === 'done') { busy = false; const mod = m.model; current = Object.assign(current || {}, { cfg: mod.cfg, vocab: mod.vocab, E: mod.E, W1: mod.W1, b1: mod.b1, W2: mod.W2, b2: mod.b2, loss: mod.loss, updated: Date.now(), sents: sentencesOf(clean($('data').value)), name: $('name').value.trim() || 'My AI' }); if (!current.id) { current.id = 'm' + Date.now().toString(36); current.created = Date.now(); } put(current).then(refreshList).then(() => { $('models').value = current.id; ui(); }); $('pbar').style.width = '100%'; $('pmsg').textContent = (m.stopped ? 'Stopped and saved.' : 'Done and saved!') + ' Try it on the right!'; ui(); drawChart(); }
    else if (m.t === 'error') { busy = false; $('err').textContent = m.error; ui(); }
    else if (m.t === 'gen') { const f = pending[m.id]; if (f) { delete pending[m.id]; f(m.text); } }
  }
  /* ---------- the chart of errors ---------- */
  let hist = [];
  function chartPush(v) { hist.push(v); drawChart(); }
  function drawChart() { const c = $('chart'), x = c.getContext('2d'), W = c.width, H = c.height; x.clearRect(0, 0, W, H); const d = hist.length ? hist : (current && current.loss) || []; if (d.length < 2) { x.fillStyle = '#8c8c8c'; x.font = '13px sans-serif'; x.fillText('The learning curve appears here while it trains', 12, H / 2); return; } const mx = Math.max.apply(0, d), mn = Math.min.apply(0, d); x.strokeStyle = '#6fd42f'; x.lineWidth = 2; x.beginPath(); d.forEach((v, i) => { const px = 12 + i / (d.length - 1) * (W - 24), py = 12 + (1 - (v - mn) / Math.max(1e-6, mx - mn)) * (H - 24); i ? x.lineTo(px, py) : x.moveTo(px, py); }); x.stroke(); x.fillStyle = '#8c8c8c'; x.font = '12px sans-serif'; x.fillText('error ' + d[0].toFixed(2) + ' to ' + d[d.length - 1].toFixed(2) + ' (lower is better)', 12, 14); }
  /* ---------- training ---------- */
  function train(more) {
    const text = clean($('data').value); if (tokensOf(text).length < 150) { $('err').textContent = 'Add at least a few hundred words first!'; return; }
    $('err').textContent = ''; busy = true; hist = more && current ? (current.loss || []).slice() : []; ui();
    if (!more) current = { name: $('name').value.trim() || 'My AI' };
    const msg = { t: 'train', text, size, epochs: +$('epochs').value, lr: more ? 0.03 : 0.06 };
    if (more && current && current.E) msg.model = { cfg: current.cfg, vocab: current.vocab, E: current.E, W1: current.W1, b1: current.b1, W2: current.W2, b2: current.b2, loss: current.loss };
    startWorker().postMessage(msg);
  }
  /* ---------- using the model ---------- */
  function idfRank(q) { if (!current || !current.sents) return []; const qt = tokensOf(q).filter((w) => w.length > 2); if (!qt.length) return []; const df = {}; const sets = current.sents.map((s) => { const st = new Set(tokensOf(s)); st.forEach((w) => { df[w] = (df[w] || 0) + 1; }); return st; }); const n = sets.length; return sets.map((st, i) => { let sc = 0, hit = 0; qt.forEach((w) => { if (st.has(w) || [...st].some((x) => x.startsWith(w.slice(0, 5)) && w.length > 4)) { sc += Math.log(1 + n / (1 + (df[w] || 0))); hit++; } }); return { i, sc: sc / Math.sqrt(Math.max(5, st.size)) * (0.6 + 0.4 * hit / qt.length), hit }; }).filter((r) => r.hit).sort((a, b) => b.sc - a.sc); }
  function gen(prompt, n, temp) { return new Promise((ok) => { const id = ++genId; pending[id] = ok; startWorker().postMessage({ t: 'gen', id, model: { cfg: current.cfg, vocab: current.vocab, E: current.E, W1: current.W1, b1: current.b1, W2: current.W2, b2: current.b2, loss: current.loss }, prompt, n, temp, topk: 8 }); }); }
  async function go() {
    if (!current || !current.E) return; const p = $('prompt').value.trim(), n = +$('len').value, t = +$('temp').value; $('go').disabled = true; $('out').innerHTML = '<span class="muted">Thinking...</span>';
    if (mode === 'ask') {
      const r = idfRank(p); if (r.length && r[0].hit >= 1) { const top = r.slice(0, 2).map((x) => esc(current.sents[x.i])); $('out').innerHTML = '<span class="q">From what you taught it:</span>\n<em>' + top.join('\n\n') + '</em>'; }
      else { const g = await gen(p.replace(/\?+$/, ''), Math.min(n, 30), t); $('out').innerHTML = '<span class="q">I could not find that in my text, so I will make something up:</span>\n' + esc(g); }
    } else { const g = await gen(p, n, t); $('out').innerHTML = '<span class="q">' + esc(p) + '</span> ' + esc(g.slice(p.length).trimStart() || g); }
    $('go').disabled = false;
  }
  /* ---------- the model list and the page ---------- */
  async function refreshList() { const ms = (await all()) || []; ms.sort((a, b) => b.updated - a.updated); $('models').innerHTML = '<option value="">New model</option>' + ms.map((m) => '<option value="' + m.id + '">' + esc(m.name) + '</option>').join(''); return ms; }
  async function load(id) { if (!id) { current = null; hist = []; $('name').value = 'My first AI'; $('pbar').style.width = '0'; $('pmsg').textContent = 'Not trained yet.'; ui(); drawChart(); return; } const ms = await all(); const m = ms.find((x) => x.id === id); if (!m) return; current = m; hist = []; $('name').value = m.name; size = m.cfg.size || 'small'; sizeUi(); $('pmsg').textContent = 'Loaded. You can try it or train it more.'; $('pbar').style.width = '100%'; if (!$('data').value && m.sents) { $('data').placeholder = 'Add the text again to train this model more (the model itself is saved).'; } ui(); drawChart(); }
  function sizeUi() { document.querySelectorAll('#size button').forEach((b) => b.classList.toggle('on', b.dataset.v === size)); $('sizeNote').textContent = SIZES[size][0] + ': ' + SIZES[size][1]; }
  function ui() {
    const has = !!(current && current.E); $('train').disabled = busy; $('stop').disabled = !busy; $('more').disabled = busy || !has; $('go').disabled = busy || !has; $('export').disabled = !has; $('del').disabled = !has || !current.id;
    const params = has ? current.cfg.V * current.cfg.d + current.cfg.N * current.cfg.d * current.cfg.h + current.cfg.h * current.cfg.V : 0;
    $('info').innerHTML = has ? '<span><b>' + esc(current.name) + '</b></span><span><b>' + params.toLocaleString() + '</b> numbers</span><span><b>' + Math.round(params * 4 / 1024) + ' KB</b></span><span><b>' + current.cfg.V + '</b> words known</span>' : '<span>No model yet</span>';
    $('go').textContent = mode === 'ask' ? 'Ask' : 'Write';
  }
  const b64 = (buf) => { const u = new Uint8Array(buf.buffer || buf); let s = ''; for (let i = 0; i < u.length; i += 8192) s += String.fromCharCode.apply(0, u.subarray(i, i + 8192)); return btoa(s); };
  const unb64 = (s) => { const b = atob(s), u = new Uint8Array(b.length); for (let i = 0; i < b.length; i++) u[i] = b.charCodeAt(i); return new Float32Array(u.buffer); };
  function exportModel() { const m = current; const o = { format: 'radii-lab', v: 1, name: m.name, cfg: m.cfg, vocab: m.vocab, loss: m.loss, sents: m.sents || [], E: b64(m.E), W1: b64(m.W1), b1: b64(m.b1), W2: b64(m.W2), b2: b64(m.b2) }; const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([JSON.stringify(o)], { type: 'application/json' })); a.download = (m.name || 'ai').replace(/[^\w -]+/g, '') + '.rlab.json'; document.body.appendChild(a); a.click(); a.remove(); }
  function importModel(file) { const fr = new FileReader(); fr.onload = () => { try { const o = JSON.parse(fr.result); if (o.format !== 'radii-lab') throw new Error('not a model'); current = { id: 'm' + Date.now().toString(36), created: Date.now(), updated: Date.now(), name: o.name || 'Imported AI', cfg: o.cfg, vocab: o.vocab, loss: o.loss || [], sents: o.sents || [], E: unb64(o.E), W1: unb64(o.W1), b1: unb64(o.b1), W2: unb64(o.W2), b2: unb64(o.b2) }; put(current).then(refreshList).then(() => { $('models').value = current.id; $('name').value = current.name; ui(); drawChart(); }); } catch (e) { $('err').textContent = 'That file is not a Lab model.'; } }; fr.readAsText(file); }
  // wiring
  $('data').addEventListener('input', stats);
  document.querySelectorAll('#size button').forEach((b) => b.addEventListener('click', () => { size = b.dataset.v; sizeUi(); }));
  $('epochs').addEventListener('input', (e) => { $('epv').textContent = e.target.value; }); $('temp').addEventListener('input', (e) => { $('tv').textContent = e.target.value; }); $('len').addEventListener('input', (e) => { $('lv').textContent = e.target.value; });
  $('train').addEventListener('click', () => train(false)); $('more').addEventListener('click', () => train(true)); $('stop').addEventListener('click', () => worker && worker.postMessage({ t: 'stop' }));
  $('clear').addEventListener('click', () => { $('data').value = ''; stats(); });
  $('files').addEventListener('click', () => $('fileIn').click()); $('fileIn').addEventListener('change', async (e) => { let t = ''; for (const f of e.target.files) t += '\n\n' + (await f.text()); $('data').value = ($('data').value + t).trim(); stats(); e.target.value = ''; });
  $('pages').addEventListener('click', () => { try { const ws = JSON.parse(localStorage.getItem('flowbin_workspace_v1') || 'null'); const ps = ws && ws.pages ? Object.values(ws.pages).filter((p) => p.type === 'page' && !p.trashed && p.body) : []; if (!ps.length) { $('err').textContent = 'No Flowbin pages were found on this address.'; return; } $('data').value = ($('data').value + '\n\n' + ps.map((p) => p.title + '.\n' + clean(p.body)).join('\n\n')).trim(); stats(); } catch (e) { $('err').textContent = 'Could not read your pages.'; } });
  $('shelf').addEventListener('click', async () => { try { const j = await (await fetch('libfacts.json?v=20261214b')).json(); $('data').value = ($('data').value + '\n\n' + j.items.map((x) => x.a).join('\n')).trim(); stats(); } catch (e) { $('err').textContent = 'Could not load the fact shelf.'; } });
  $('tabs').addEventListener('click', (e) => { const b = e.target.closest('button'); if (!b) return; mode = b.dataset.t; document.querySelectorAll('#tabs button').forEach((x) => x.classList.toggle('on', x === b)); $('prompt').placeholder = mode === 'ask' ? 'What is a bear?' : 'Once upon a time'; ui(); });
  $('go').addEventListener('click', go); $('prompt').addEventListener('keydown', (e) => { if (e.key === 'Enter' && !$('go').disabled) go(); });
  $('copy').addEventListener('click', () => { navigator.clipboard && navigator.clipboard.writeText($('out').textContent); });
  $('models').addEventListener('change', (e) => load(e.target.value)); $('newm').addEventListener('click', () => { $('models').value = ''; load(''); });
  $('export').addEventListener('click', exportModel); $('import').addEventListener('click', () => $('impIn').click()); $('impIn').addEventListener('change', (e) => { if (e.target.files[0]) importModel(e.target.files[0]); e.target.value = ''; });
  $('del').addEventListener('click', async () => { if (current && current.id && confirm('Delete "' + current.name + '"?')) { await rem(current.id); current = null; await refreshList(); $('models').value = ''; load(''); } });
  stats(); sizeUi(); ui(); drawChart(); refreshList();
})();
