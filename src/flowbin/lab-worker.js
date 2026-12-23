/* Radii Lab worker (Unlicense / CC0): trains and runs a tiny neural language model off the main thread, so the page never lags.
   The model reads the last N words, looks each one up in an embedding table, mixes them in one tanh layer and predicts the next word (the core idea of a language model, kept small). */
'use strict';
let stopFlag = false;
const TOK = /[A-Za-z0-9À-ɏ]+(?:['’\-][A-Za-z0-9À-ɏ]+)*|[.,!?;:()"\n]/g;
const SIZES = { tiny: { V: 600, d: 16, h: 32, cap: 20000 }, small: { V: 1200, d: 24, h: 64, cap: 16000 }, medium: { V: 2500, d: 32, h: 96, cap: 12000 } };
function tokenize(text) { return (String(text).replace(/\r/g, '').replace(/\n{2,}/g, '\n').toLowerCase().match(TOK) || []); }
function rnd(n, s) { const a = new Float32Array(n); for (let i = 0; i < n; i++) a[i] = (Math.random() * 2 - 1) * s; return a; }
function build(text, size, N) {
  const cfg = SIZES[size] || SIZES.small, toks = tokenize(text), freq = new Map();
  toks.forEach((t) => freq.set(t, (freq.get(t) || 0) + 1));
  const vocab = ['<s>', '<unk>', ...[...freq.entries()].sort((a, b) => b[1] - a[1]).slice(0, cfg.V - 2).map((x) => x[0])], idx = new Map(vocab.map((w, i) => [w, i]));
  const V = vocab.length, d = cfg.d, h = cfg.h;
  return { cfg: { N, d, h, V, size }, vocab, idx, toks, E: rnd(V * d, 0.3), W1: rnd(N * d * h, Math.sqrt(1 / (N * d))), b1: new Float32Array(h), W2: rnd(h * V, Math.sqrt(1 / h)), b2: new Float32Array(V), loss: [] };
}
function step(m, ctx, y, lr, buf) {
  const { N, d, h, V } = m.cfg, E = m.E, W1 = m.W1, b1 = m.b1, W2 = m.W2, b2 = m.b2, x = buf.x, a = buf.a, lg = buf.lg, da = buf.da, dx = buf.dx, ND = N * d;
  for (let j = 0; j < N; j++) { const o = ctx[j] * d; for (let k = 0; k < d; k++) x[j * d + k] = E[o + k]; }
  for (let j = 0; j < h; j++) { let s = b1[j]; for (let i = 0; i < ND; i++) s += x[i] * W1[i * h + j]; a[j] = Math.tanh(s); }
  for (let v = 0; v < V; v++) lg[v] = b2[v];
  for (let j = 0; j < h; j++) { const aj = a[j], o = j * V; for (let v = 0; v < V; v++) lg[v] += aj * W2[o + v]; }
  let mx = -1e9; for (let v = 0; v < V; v++) if (lg[v] > mx) mx = lg[v]; let z = 0; for (let v = 0; v < V; v++) { lg[v] = Math.exp(lg[v] - mx); z += lg[v]; }
  const loss = -Math.log(Math.max(1e-9, lg[y] / z));
  for (let v = 0; v < V; v++) lg[v] /= z; lg[y] -= 1;
  for (let j = 0; j < h; j++) { const o = j * V; let s = 0; for (let v = 0; v < V; v++) { s += W2[o + v] * lg[v]; W2[o + v] -= lr * a[j] * lg[v]; } da[j] = s * (1 - a[j] * a[j]); }
  for (let v = 0; v < V; v++) b2[v] -= lr * lg[v];
  dx.fill(0);
  for (let i = 0; i < ND; i++) { const o = i * h; let s = 0; for (let j = 0; j < h; j++) { s += W1[o + j] * da[j]; W1[o + j] -= lr * x[i] * da[j]; } dx[i] = s; }
  for (let j = 0; j < h; j++) b1[j] -= lr * da[j];
  for (let j = 0; j < N; j++) { const o = ctx[j] * d; for (let k = 0; k < d; k++) E[o + k] -= lr * dx[j * d + k]; }
  return loss;
}
function forwardProbs(m, ctx) {
  const { N, d, h, V } = m.cfg, x = new Float32Array(N * d), a = new Float32Array(h), lg = new Float32Array(V);
  for (let j = 0; j < N; j++) { const o = ctx[j] * d; for (let k = 0; k < d; k++) x[j * d + k] = m.E[o + k]; }
  for (let j = 0; j < h; j++) { let s = m.b1[j]; for (let i = 0; i < N * d; i++) s += x[i] * m.W1[i * h + j]; a[j] = Math.tanh(s); }
  for (let v = 0; v < V; v++) lg[v] = m.b2[v];
  for (let j = 0; j < h; j++) { const o = j * V; for (let v = 0; v < V; v++) lg[v] += a[j] * m.W2[o + v]; }
  return lg;
}
function detok(ws) {
  let out = '', cap = true;
  ws.forEach((w) => {
    if (w === '<s>' || w === '<unk>') return;
    if (w === '\n') { out += '\n'; cap = true; return; }
    if (/^[.,!?;:)]$/.test(w)) { out = out.replace(/\s+$/, '') + w; if (/[.!?]/.test(w)) cap = true; return; }
    if (w === '(' || w === '"') { out += (out && !/\s$/.test(out) ? ' ' : '') + w; return; }
    let t = w === 'i' ? 'I' : w.replace(/^i'/, "I'"); if (cap) { t = t[0].toUpperCase() + t.slice(1); cap = false; }
    out += (out && !/[\s("]$/.test(out) ? ' ' : '') + t;
  });
  return out.trim();
}
function generate(m, prompt, n, temp, topk) {
  const N = m.cfg.N, idx = new Map(m.vocab.map((w, i) => [w, i])), ids = []; for (let i = 0; i < N; i++) ids.push(0);
  tokenize(prompt).forEach((t) => ids.push(idx.has(t) ? idx.get(t) : 1));
  const out = tokenize(prompt).map((t) => t), recent = []; let sentences = 0;
  for (let s = 0; s < n; s++) {
    const lg = forwardProbs(m, ids.slice(-N)), V = lg.length;
    for (let v = 0; v < V; v++) { lg[v] /= Math.max(0.05, temp); }
    lg[0] = -1e9; lg[1] = -1e9; recent.slice(-12).forEach((r) => { lg[r] -= 1.2; });
    const cand = []; for (let v = 0; v < V; v++) cand.push(v); cand.sort((a, b) => lg[b] - lg[a]); const top = cand.slice(0, Math.max(2, topk)); let mx = lg[top[0]], z = 0; const pr = top.map((v) => { const p = Math.exp(lg[v] - mx); z += p; return p; });
    let r = Math.random() * z, pick = top[0]; for (let i = 0; i < top.length; i++) { r -= pr[i]; if (r <= 0) { pick = top[i]; break; } }
    ids.push(pick); recent.push(pick); const w = m.vocab[pick]; out.push(w); if (/^[.!?]$/.test(w)) { sentences++; if (sentences >= 3 && s > n * 0.6) break; }
  }
  return detok(out);
}
function sample(m) { try { return generate(m, '', 22, 0.8, 8); } catch (e) { return ''; } }
async function train(msg) {
  stopFlag = false; const N = 4, m = msg.model ? hydrate(msg.model) : build(msg.text, msg.size, N);
  if (!m.toks) { m.toks = tokenize(msg.text); }
  const ids = []; for (let i = 0; i < N; i++) ids.push(0); m.toks.forEach((t) => ids.push(m.idx.has(t) ? m.idx.get(t) : 1));
  const total = ids.length - N; if (total < 50) { postMessage({ t: 'error', error: 'That is too little text to learn from. Add a few paragraphs (at least a few hundred words)!' }); return; }
  const cap = Math.min(total, (SIZES[m.cfg.size] || SIZES.small).cap), epochs = msg.epochs, buf = { x: new Float32Array(N * m.cfg.d), a: new Float32Array(m.cfg.h), lg: new Float32Array(m.cfg.V), da: new Float32Array(m.cfg.h), dx: new Float32Array(N * m.cfg.d) };
  let t0 = Date.now(); const base = msg.lr || 0.06;
  for (let ep = 0; ep < epochs && !stopFlag; ep++) {
    const lr = base * (1 - ep / (epochs * 1.15)) + 0.006; let sum = 0, cnt = 0; const ctx = new Int32Array(N);
    for (let s = 0; s < cap && !stopFlag; s++) {
      const i = N + Math.floor(Math.random() * total); for (let j = 0; j < N; j++) ctx[j] = ids[i - N + j];
      sum += step(m, ctx, ids[i], lr, buf); cnt++;
      if (s % 400 === 399) { if (Date.now() - t0 > 250) { postMessage({ t: 'prog', epoch: ep + 1, epochs, pct: (ep + s / cap) / epochs, loss: sum / cnt }); t0 = Date.now(); } await new Promise((r) => setTimeout(r, 0)); }
    }
    if (cnt) { m.loss.push(sum / cnt); postMessage({ t: 'prog', epoch: ep + 1, epochs, pct: (ep + 1) / epochs, loss: sum / cnt, sample: sample(m), epochDone: true }); }
  }
  postMessage({ t: 'done', model: pack(m), stopped: stopFlag }, [m.E.buffer, m.W1.buffer, m.b1.buffer, m.W2.buffer, m.b2.buffer].filter((b, i, a) => a.indexOf(b) === i));
}
function pack(m) { return { cfg: m.cfg, vocab: m.vocab, E: m.E, W1: m.W1, b1: m.b1, W2: m.W2, b2: m.b2, loss: m.loss }; }
function hydrate(p) { const m = Object.assign({}, p); m.idx = new Map(p.vocab.map((w, i) => [w, i])); m.E = new Float32Array(p.E); m.W1 = new Float32Array(p.W1); m.b1 = new Float32Array(p.b1); m.W2 = new Float32Array(p.W2); m.b2 = new Float32Array(p.b2); m.loss = (p.loss || []).slice(); return m; }
onmessage = (ev) => {
  const m = ev.data;
  if (m.t === 'train') train(m).catch((e) => postMessage({ t: 'error', error: String(e && e.message || e) }));
  else if (m.t === 'stop') stopFlag = true;
  else if (m.t === 'gen') { try { postMessage({ t: 'gen', id: m.id, text: generate(hydrate(m.model), m.prompt || '', m.n || 40, m.temp || 0.8, m.topk || 8) }); } catch (e) { postMessage({ t: 'gen', id: m.id, text: '', error: String(e) }); } }
  else if (m.t === 'ppl') { try { const mm = hydrate(m.model); postMessage({ t: 'ppl', ppl: Math.exp(mm.loss[mm.loss.length - 1] || 0) }); } catch (e) { /* none */ } }
};
