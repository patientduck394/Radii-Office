# radix: js
# CodaLM: runs a small byte-level language model (a Llama-style transformer) right in the browser. Unlicense / CC0.
# The weights are trained on Google Colab with coda_lm_colab.ipynb and exported as coda-lm.json + coda-lm.bin (int8 per row).
# Architecture: byte embedding (tied with the output), N x [RMSNorm, attention with RoPE, RMSNorm, SwiGLU], final RMSNorm.
# Everything is plain Float32Array math with a key/value cache, so each new byte costs one pass, not a whole re-read.
def _cbms1v_1(root):
    js("'use strict'")
    class Model:
        def constructor(cfg, T):
            this.cfg = cfg
            this.T = T
            this.d = cfg.dim
            this.L = cfg.layers
            this.H = cfg.heads
            this.hd = cfg.dim / cfg.heads
            this.ff = cfg.ffn
            this.V = cfg.vocab
            this.ctx = cfg.ctx
            hd = this.hd
            half = hd / 2
            this.cos = new Float32Array(this.ctx * half)
            this.sin = new Float32Array(this.ctx * half)
            cfor let p = 0; p < this.ctx; p += 1:
                cfor let i = 0; i < half; i += 1:
                    const a = p * Math.pow(cfg.theta or 10000, (-i) / half)
                    this.cos[(p * half) + i] = Math.cos(a)
                    this.sin[(p * half) + i] = Math.sin(a)
            this.reset()
            d = this.d
            this.x = new Float32Array(d)
            this.xn = new Float32Array(d)
            this.q = new Float32Array(d)
            this.k = new Float32Array(d)
            this.v = new Float32Array(d)
            this.ao = new Float32Array(d)
            this.o = new Float32Array(d)
            this.h1 = new Float32Array(this.ff)
            this.h3 = new Float32Array(this.ff)
            this.att = new Float32Array(this.ctx)
            this.logits = new Float32Array(this.V)
        def reset():
            n = (this.L * this.ctx) * this.d
            this.kc = new Float32Array(n)
            this.vc = new Float32Array(n)
            this.pos = 0
        # out[i] = sum_j W[i][j] * x[j]   (W is rows x cols, row-major)
        @staticmethod
        def matvec(out, W, x, rows, cols):
            cfor let i = 0, o = 0; i < rows; i += 1, o += cols:
                let s = 0
                cfor let j = 0; j < cols; j += 1:
                    s += W[o + j] * x[j]
                out[i] = s
        @staticmethod
        def rms(out, x, g, n):
            s = 0
            cfor let i = 0; i < n; i += 1:
                s += x[i] * x[i]
            r = 1 / Math.sqrt((s / n) + 1e-5)
            cfor let i = 0; i < n; i += 1:
                out[i] = (x[i] * r) * g[i]
        # feed one byte, get the logits for the next one
        def step(tok):
            js(r"""const { d, hd, H, L, ff, ctx, T } = this, half = hd / 2, pos = this.pos;""")
            declare d, hd, H, L, ff, ctx, T, half, pos
            if pos >= ctx:
                raise new Error("context is full")
            x = this.x
            xn = this.xn
            q = this.q
            k = this.k
            v = this.v
            ao = this.ao
            o = this.o
            M = Model
            E = T.embed
            cfor let i = 0; i < d; i += 1:
                x[i] = E[(tok * d) + i]
            scale = 1 / Math.sqrt(hd)
            cfor let l = 0; l < L; l += 1:
                const P = T.layers[l]
                M.rms(xn, x, P.attnNorm, d)
                M.matvec(q, P.wq, xn, d, d)
                M.matvec(k, P.wk, xn, d, d)
                M.matvec(v, P.wv, xn, d, d)
                cfor let h = 0; h < H; h += 1:
                    const b = h * hd
                    cfor let i = 0; i < half; i += 1:
                        const c = this.cos[(pos * half) + i]
                        const s = this.sin[(pos * half) + i]
                        const q0 = q[b + i]
                        const q1 = q[(b + i) + half]
                        q[b + i] = (q0 * c) - (q1 * s)
                        q[(b + i) + half] = (q1 * c) + (q0 * s)
                        const k0 = k[b + i]
                        const k1 = k[(b + i) + half]
                        k[b + i] = (k0 * c) - (k1 * s)
                        k[(b + i) + half] = (k1 * c) + (k0 * s)
                const base = (l * ctx) * d
                this.kc.set(k, base + (pos * d))
                this.vc.set(v, base + (pos * d))
                const att = this.att
                cfor let h = 0; h < H; h += 1:
                    const b = h * hd
                    let mx = -1e30
                    cfor let t = 0; t <= pos; t += 1:
                        let s = 0
                        const kb = (base + (t * d)) + b
                        cfor let i = 0; i < hd; i += 1:
                            s += q[b + i] * this.kc[kb + i]
                        s *= scale
                        att[t] = s
                        if s > mx:
                            mx = s
                    let sum = 0
                    cfor let t = 0; t <= pos; t += 1:
                        const e = Math.exp(att[t] - mx)
                        att[t] = e
                        sum += e
                    cfor let i = 0; i < hd; i += 1:
                        ao[b + i] = 0
                    cfor let t = 0; t <= pos; t += 1:
                        const w = att[t] / sum
                        const vb = (base + (t * d)) + b
                        cfor let i = 0; i < hd; i += 1:
                            ao[b + i] += w * this.vc[vb + i]
                M.matvec(o, P.wo, ao, d, d)
                cfor let i = 0; i < d; i += 1:
                    x[i] += o[i]
                M.rms(xn, x, P.ffnNorm, d)
                M.matvec(this.h1, P.w1, xn, ff, d)
                M.matvec(this.h3, P.w3, xn, ff, d)
                cfor let i = 0; i < ff; i += 1:
                    const a = this.h1[i]
                    this.h1[i] = (a / (1 + Math.exp(-a))) * this.h3[i]
                M.matvec(o, P.w2, this.h1, d, ff)
                cfor let i = 0; i < d; i += 1:
                    x[i] += o[i]
            M.rms(xn, x, T.finalNorm, d)
            M.matvec(this.logits, E, xn, this.V, d)
            this.pos += 1
            return this.logits
        def feed(bytes):
            lg = None
            cfor let i = 0; i < bytes.length; i += 1:
                lg = this.step(bytes[i])
            return lg
    # full-sequence forward without any cache: slow, used only to check that the cached path gives the same answers
    def slowLogits(model, bytes):
        m = new Model(model.cfg, model.T)
        lg = m.feed(bytes)
        return Float32Array.from(lg)
    def sample(logits, o):
        V = logits.length
        temp = 0.7 if (o.temp == None) else o.temp
        if temp <= 0:
            let b = 0
            cfor let i = 1; i < V; i += 1:
                if logits[i] > logits[b]:
                    b = i
            return b
        idx = Array.from({"length": V}, lambda _, i: i).sort(lambda a, b: logits[b] - logits[a])
        kk = Math.min(o.topK or 40, V)
        mx = logits[idx[0]]
        ps = []
        sum = 0
        cfor let i = 0; i < kk; i += 1:
            const p = Math.exp((logits[idx[i]] - mx) / temp)
            ps.push(p)
            sum += p
        cut = kk
        acc = 0
        tp = o.topP or 0.95
        cfor let i = 0; i < kk; i += 1:
            acc += ps[i] / sum
            if acc >= tp:
                cut = i + 1
                break
        tot = 0
        cfor let i = 0; i < cut; i += 1:
            tot += ps[i]
        r = (o.rand() if o.rand else Math.random()) * tot
        cfor let i = 0; i < cut; i += 1:
            r -= ps[i]
            if r <= 0:
                return idx[i]
        return idx[0]
    dec = new TextDecoder("utf-8", {"fatal": False}) if ((typeof(TextDecoder)) != "undefined") else None
    enc = new TextEncoder() if ((typeof(TextEncoder)) != "undefined") else None
    # continue some text. opts: max (bytes), temp, topK, topP, stop (array of strings), onText(text so far), shouldStop()
    async def generate(model, prompt, opts):
        opts = opts or {}
        bytes = Array.from(enc.encode(prompt))
        if bytes.length > (model.ctx - 8):
            bytes = bytes.slice(bytes.length - (model.ctx - 8))
        model.reset()
        lg = model.feed(bytes)
        out = []
        max = Math.min(opts.max or 200, (model.ctx - bytes.length) - 1)
        cfor let i = 0; i < max; i += 1:
            const t = sample(lg, opts)
            out.push(t)
            const text = dec.decode(new Uint8Array(out))
            if opts.onText:
                opts.onText(text)
            if opts.stop and opts.stop.some(lambda s: text.indexOf(s) >= 0):
                break
            if opts.shouldStop and opts.shouldStop():
                break
            if (i % 8) == 7:
                await new Promise(lambda r: setTimeout(r, 0))
            # let the page breathe
            lg = model.step(t)
        let text = dec.decode(new Uint8Array(out))
        if opts.stop:
            @arrow
            def _cbms1v_2(s):
                k = text.indexOf(s)
                if k >= 0:
                    text = text.slice(0, k)
            opts.stop.forEach(_cbms1v_2)
        return text
    async def load(base):
        base = base or ""
        cfg = await (await fetch(base + "coda-lm.json")).json()
        buf = await (await fetch(base + "coda-lm.bin")).arrayBuffer()
        T = {"layers": []}
        dv = new DataView(buf)
        @arrow
        def _cbms1v_3(name):
            t = cfg.tensors[name]
            if not t:
                raise new Error("missing tensor " + name)
            n = t.shape.reduce(lambda a, b: a * b, 1)
            if t.type == "f32":
                const a = new Float32Array(n)
                cfor let i = 0; i < n; i += 1:
                    a[i] = dv.getFloat32(t.offset + (i * 4), True)
                return a
            rows = t.shape[0]
            cols = n / rows
            const a = new Float32Array(n)
            i8 = new Int8Array(buf, t.offset, n)
            cfor let r = 0; r < rows; r += 1:
                const s = dv.getFloat32(t.scaleOffset + (r * 4), True)
                cfor let c = 0; c < cols; c += 1:
                    a[(r * cols) + c] = i8[(r * cols) + c] * s
            return a
        get = _cbms1v_3
        T.embed = get("embed")
        T.finalNorm = get("final_norm")
        cfor let l = 0; l < cfg.layers; l += 1:
            T.layers.push({"attnNorm": get(("l" + l) + ".attn_norm"), "wq": get(("l" + l) + ".wq"), "wk": get(("l" + l) + ".wk"), "wv": get(("l" + l) + ".wv"), "wo": get(("l" + l) + ".wo"), "ffnNorm": get(("l" + l) + ".ffn_norm"), "w1": get(("l" + l) + ".w1"), "w3": get(("l" + l) + ".w3"), "w2": get(("l" + l) + ".w2")})
        model = new Model(cfg, T)
        # the notebook stores what PyTorch said for one input: the browser must agree, or something is wrong with the export
        if cfg.selfcheck:
            const lg = model.feed(cfg.selfcheck.bytes)
            const top = Array.from(lg).map(lambda v, i: [v, i]).sort(lambda a, b: b[0] - a[0]).slice(0, 5)
            const ok = cfg.selfcheck.top.every(lambda t, i: (top[i][1] == t[0]) and (Math.abs(top[i][0] - t[1]) < 0.05))
            model.selfcheck = {"ok": ok, "got": top.map(lambda x: [x[1], +x[0].toFixed(3)]), "want": cfg.selfcheck.top}
            model.reset()
        return model
    root.CodaLM = {"Model": Model, "load": load, "generate": generate, "sample": sample, "slowLogits": slowLogits}
_cbms1v_1(window if ((typeof(window)) != "undefined") else globalThis)
