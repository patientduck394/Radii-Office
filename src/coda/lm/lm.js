/* CodaLM: runs a small byte-level language model (a Llama-style transformer) right in the browser. Unlicense / CC0.
   The weights are trained on Google Colab with coda_lm_colab.ipynb and exported as coda-lm.json + coda-lm.bin (int8 per row).
   Architecture: byte embedding (tied with the output), N x [RMSNorm, attention with RoPE, RMSNorm, SwiGLU], final RMSNorm.
   Everything is plain Float32Array math with a key/value cache, so each new byte costs one pass, not a whole re-read. */
(function (root) {
    'use strict';
    class Model {
        constructor(cfg, T) {
            this.cfg = cfg; this.T = T; this.d = cfg.dim; this.L = cfg.layers; this.H = cfg.heads; this.hd = cfg.dim / cfg.heads; this.ff = cfg.ffn; this.V = cfg.vocab; this.ctx = cfg.ctx;
            const hd = this.hd, half = hd / 2; this.cos = new Float32Array(this.ctx * half); this.sin = new Float32Array(this.ctx * half);
            for (let p = 0; p < this.ctx; p++) for (let i = 0; i < half; i++) { const a = p * Math.pow(cfg.theta || 10000, -i / half); this.cos[p * half + i] = Math.cos(a); this.sin[p * half + i] = Math.sin(a); }
            this.reset();
            const d = this.d; this.x = new Float32Array(d); this.xn = new Float32Array(d); this.q = new Float32Array(d); this.k = new Float32Array(d); this.v = new Float32Array(d); this.ao = new Float32Array(d); this.o = new Float32Array(d);
            this.h1 = new Float32Array(this.ff); this.h3 = new Float32Array(this.ff); this.att = new Float32Array(this.ctx); this.logits = new Float32Array(this.V);
        }
        reset() { const n = this.L * this.ctx * this.d; this.kc = new Float32Array(n); this.vc = new Float32Array(n); this.pos = 0; }
        // out[i] = sum_j W[i][j] * x[j]   (W is rows x cols, row-major)
        static matvec(out, W, x, rows, cols) { for (let i = 0, o = 0; i < rows; i++, o += cols) { let s = 0; for (let j = 0; j < cols; j++) s += W[o + j] * x[j]; out[i] = s; } }
        static rms(out, x, g, n) { let s = 0; for (let i = 0; i < n; i++) s += x[i] * x[i]; const r = 1 / Math.sqrt(s / n + 1e-5); for (let i = 0; i < n; i++) out[i] = x[i] * r * g[i]; }
        // feed one byte, get the logits for the next one
        step(tok) {
            const { d, hd, H, L, ff, ctx, T } = this, half = hd / 2, pos = this.pos; if (pos >= ctx) throw new Error('context is full');
            const x = this.x, xn = this.xn, q = this.q, k = this.k, v = this.v, ao = this.ao, o = this.o, M = Model;
            const E = T.embed; for (let i = 0; i < d; i++) x[i] = E[tok * d + i];
            const scale = 1 / Math.sqrt(hd);
            for (let l = 0; l < L; l++) {
                const P = T.layers[l];
                M.rms(xn, x, P.attnNorm, d);
                M.matvec(q, P.wq, xn, d, d); M.matvec(k, P.wk, xn, d, d); M.matvec(v, P.wv, xn, d, d);
                for (let h = 0; h < H; h++) { const b = h * hd; for (let i = 0; i < half; i++) { const c = this.cos[pos * half + i], s = this.sin[pos * half + i]; const q0 = q[b + i], q1 = q[b + i + half]; q[b + i] = q0 * c - q1 * s; q[b + i + half] = q1 * c + q0 * s; const k0 = k[b + i], k1 = k[b + i + half]; k[b + i] = k0 * c - k1 * s; k[b + i + half] = k1 * c + k0 * s; } }
                const base = l * ctx * d; this.kc.set(k, base + pos * d); this.vc.set(v, base + pos * d);
                const att = this.att;
                for (let h = 0; h < H; h++) {
                    const b = h * hd; let mx = -1e30;
                    for (let t = 0; t <= pos; t++) { let s = 0; const kb = base + t * d + b; for (let i = 0; i < hd; i++) s += q[b + i] * this.kc[kb + i]; s *= scale; att[t] = s; if (s > mx) mx = s; }
                    let sum = 0; for (let t = 0; t <= pos; t++) { const e = Math.exp(att[t] - mx); att[t] = e; sum += e; }
                    for (let i = 0; i < hd; i++) ao[b + i] = 0;
                    for (let t = 0; t <= pos; t++) { const w = att[t] / sum, vb = base + t * d + b; for (let i = 0; i < hd; i++) ao[b + i] += w * this.vc[vb + i]; }
                }
                M.matvec(o, P.wo, ao, d, d); for (let i = 0; i < d; i++) x[i] += o[i];
                M.rms(xn, x, P.ffnNorm, d);
                M.matvec(this.h1, P.w1, xn, ff, d); M.matvec(this.h3, P.w3, xn, ff, d);
                for (let i = 0; i < ff; i++) { const a = this.h1[i]; this.h1[i] = (a / (1 + Math.exp(-a))) * this.h3[i]; }
                M.matvec(o, P.w2, this.h1, d, ff); for (let i = 0; i < d; i++) x[i] += o[i];
            }
            M.rms(xn, x, T.finalNorm, d);
            M.matvec(this.logits, E, xn, this.V, d);
            this.pos++; return this.logits;
        }
        feed(bytes) { let lg = null; for (let i = 0; i < bytes.length; i++) lg = this.step(bytes[i]); return lg; }
    }
    // full-sequence forward without any cache: slow, used only to check that the cached path gives the same answers
    function slowLogits(model, bytes) { const m = new Model(model.cfg, model.T); const lg = m.feed(bytes); return Float32Array.from(lg); }

    function sample(logits, o) {
        const V = logits.length, temp = o.temp == null ? 0.7 : o.temp;
        if (temp <= 0) { let b = 0; for (let i = 1; i < V; i++) if (logits[i] > logits[b]) b = i; return b; }
        const idx = Array.from({ length: V }, (_, i) => i).sort((a, b) => logits[b] - logits[a]);
        const kk = Math.min(o.topK || 40, V); let mx = logits[idx[0]], ps = [], sum = 0;
        for (let i = 0; i < kk; i++) { const p = Math.exp((logits[idx[i]] - mx) / temp); ps.push(p); sum += p; }
        let cut = kk, acc = 0; const tp = o.topP || 0.95; for (let i = 0; i < kk; i++) { acc += ps[i] / sum; if (acc >= tp) { cut = i + 1; break; } }
        let tot = 0; for (let i = 0; i < cut; i++) tot += ps[i]; let r = (o.rand ? o.rand() : Math.random()) * tot;
        for (let i = 0; i < cut; i++) { r -= ps[i]; if (r <= 0) return idx[i]; } return idx[0];
    }
    const dec = typeof TextDecoder !== 'undefined' ? new TextDecoder('utf-8', { fatal: false }) : null;
    const enc = typeof TextEncoder !== 'undefined' ? new TextEncoder() : null;
    // continue some text. opts: max (bytes), temp, topK, topP, stop (array of strings), onText(text so far), shouldStop()
    async function generate(model, prompt, opts) {
        opts = opts || {}; let bytes = Array.from(enc.encode(prompt)); if (bytes.length > model.ctx - 8) bytes = bytes.slice(bytes.length - (model.ctx - 8));
        model.reset(); let lg = model.feed(bytes); const out = []; const max = Math.min(opts.max || 200, model.ctx - bytes.length - 1);
        for (let i = 0; i < max; i++) {
            const t = sample(lg, opts); out.push(t); const text = dec.decode(new Uint8Array(out));
            if (opts.onText) opts.onText(text);
            if (opts.stop && opts.stop.some((s) => text.indexOf(s) >= 0)) break;
            if (opts.shouldStop && opts.shouldStop()) break;
            if (i % 8 === 7) await new Promise((r) => setTimeout(r, 0)); // let the page breathe
            lg = model.step(t);
        }
        let text = dec.decode(new Uint8Array(out)); if (opts.stop) opts.stop.forEach((s) => { const k = text.indexOf(s); if (k >= 0) text = text.slice(0, k); });
        return text;
    }
    async function load(base) {
        base = base || '';
        const cfg = await (await fetch(base + 'coda-lm.json')).json();
        const buf = await (await fetch(base + 'coda-lm.bin')).arrayBuffer();
        const T = { layers: [] }; const dv = new DataView(buf);
        const get = (name) => { const t = cfg.tensors[name]; if (!t) throw new Error('missing tensor ' + name); const n = t.shape.reduce((a, b) => a * b, 1); if (t.type === 'f32') { const a = new Float32Array(n); for (let i = 0; i < n; i++) a[i] = dv.getFloat32(t.offset + i * 4, true); return a; } const rows = t.shape[0], cols = n / rows, a = new Float32Array(n); const i8 = new Int8Array(buf, t.offset, n); for (let r = 0; r < rows; r++) { const s = dv.getFloat32(t.scaleOffset + r * 4, true); for (let c = 0; c < cols; c++) a[r * cols + c] = i8[r * cols + c] * s; } return a; };
        T.embed = get('embed'); T.finalNorm = get('final_norm');
        for (let l = 0; l < cfg.layers; l++) T.layers.push({ attnNorm: get('l' + l + '.attn_norm'), wq: get('l' + l + '.wq'), wk: get('l' + l + '.wk'), wv: get('l' + l + '.wv'), wo: get('l' + l + '.wo'), ffnNorm: get('l' + l + '.ffn_norm'), w1: get('l' + l + '.w1'), w3: get('l' + l + '.w3'), w2: get('l' + l + '.w2') });
        const model = new Model(cfg, T);
        // the notebook stores what PyTorch said for one input: the browser must agree, or something is wrong with the export
        if (cfg.selfcheck) { const lg = model.feed(cfg.selfcheck.bytes); const top = Array.from(lg).map((v, i) => [v, i]).sort((a, b) => b[0] - a[0]).slice(0, 5); const ok = cfg.selfcheck.top.every((t, i) => top[i][1] === t[0] && Math.abs(top[i][0] - t[1]) < 0.05); model.selfcheck = { ok, got: top.map((x) => [x[1], +x[0].toFixed(3)]), want: cfg.selfcheck.top }; model.reset(); }
        return model;
    }
    root.CodaLM = { Model, load, generate, sample, slowLogits };
})(typeof window !== 'undefined' ? window : globalThis);
