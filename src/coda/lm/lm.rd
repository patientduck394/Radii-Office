# radix: js
# CodaLM: runs a small byte-level language model (a Llama-style transformer) right in the browser. Unlicense / CC0.
# The weights are trained on Google Colab with coda_lm_colab.ipynb and exported as coda-lm.json + coda-lm.bin (int8 per row).
# Architecture: byte embedding (tied with the output), N x [RMSNorm, attention with RoPE, RMSNorm, SwiGLU], final RMSNorm.
# Everything is plain Float32Array math with a key/value cache, so each new byte costs one pass, not a whole re-read.
def fn_root_ms1v(root):
    use strict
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
            this.cos = Float32Array(this.ctx * half)
            this.sin = Float32Array(this.ctx * half)
            cfor let p = 0; p < this.ctx; p += 1:
                for i in range(half):
                    a = p * Math.pow(cfg.theta or 10000, -i / half)
                    this.cos[p * half + i] = Math.cos(a)
                    this.sin[p * half + i] = Math.sin(a)
            this.reset()
            d = this.d
            this.x = Float32Array(d)
            this.xn = Float32Array(d)
            this.q = Float32Array(d)
            this.k = Float32Array(d)
            this.v = Float32Array(d)
            this.ao = Float32Array(d)
            this.o = Float32Array(d)
            this.h1 = Float32Array(this.ff)
            this.h3 = Float32Array(this.ff)
            this.att = Float32Array(this.ctx)
            this.logits = Float32Array(this.V)
        def reset():
            n = this.L * this.ctx * this.d
            this.kc = Float32Array(n)
            this.vc = Float32Array(n)
            this.pos = 0
        # out[i] = sum_j W[i][j] * x[j]   (W is rows x cols, row-major)
        @staticmethod
        def matvec(out, W, x, rows, cols):
            cfor let i = 0, o = 0; i < rows; i += 1, o += cols:
                s = 0
                for j in range(cols):
                    s += W[o + j] * x[j]
                out[i] = s
        @staticmethod
        def rms(out, x, g, n):
            s = 0
            for i in range(n):
                s += x[i] * x[i]
            r = 1 / Math.sqrt(s / n + 1e-5)
            for i in range(n):
                out[i] = x[i] * r * g[i]
        # feed one byte, get the logits for the next one
        def step(tok):
            js(r"""const { d, hd, H, L, ff, ctx, T } = this, half = hd / 2, pos = this.pos;""")
            declare d, hd, H, L, ff, ctx, T, half, pos
            if pos >= ctx:
                raise Error("context is full")
            x = this.x
            xn = this.xn
            q = this.q
            k = this.k
            v = this.v
            ao = this.ao
            o = this.o
            M = Model
            E = T.embed
            for i in range(d):
                x[i] = E[tok * d + i]
            scale = 1 / Math.sqrt(hd)
            for l in range(L):
                P = T.layers[l]
                M.rms(xn, x, P.attnNorm, d)
                M.matvec(q, P.wq, xn, d, d)
                M.matvec(k, P.wk, xn, d, d)
                M.matvec(v, P.wv, xn, d, d)
                for h in range(H):
                    const b = h * hd
                    for i in range(half):
                        c = this.cos[pos * half + i]
                        const s = this.sin[pos * half + i]
                        q0 = q[b + i]
                        q1 = q[b + i + half]
                        q[b + i] = q0 * c - q1 * s
                        q[b + i + half] = q1 * c + q0 * s
                        k0 = k[b + i]
                        k1 = k[b + i + half]
                        k[b + i] = k0 * c - k1 * s
                        k[b + i + half] = k1 * c + k0 * s
                base = l * ctx * d
                this.kc.set(k, base + pos * d)
                this.vc.set(v, base + pos * d)
                att = this.att
                for h in range(H):
                    const b = h * hd
                    mx = -1e30
                    cfor let t = 0; t <= pos; t += 1:
                        let s = 0
                        kb = base + t * d + b
                        for i in range(hd):
                            s += q[b + i] * this.kc[kb + i]
                        s *= scale
                        att[t] = s
                        if s > mx:
                            mx = s
                    sum = 0
                    cfor let t = 0; t <= pos; t += 1:
                        e = Math.exp(att[t] - mx)
                        att[t] = e
                        sum += e
                    for i in range(hd):
                        ao[b + i] = 0
                    cfor let t = 0; t <= pos; t += 1:
                        w = att[t] / sum
                        vb = base + t * d + b
                        for i in range(hd):
                            ao[b + i] += w * this.vc[vb + i]
                M.matvec(o, P.wo, ao, d, d)
                for i in range(d):
                    x[i] += o[i]
                M.rms(xn, x, P.ffnNorm, d)
                M.matvec(this.h1, P.w1, xn, ff, d)
                M.matvec(this.h3, P.w3, xn, ff, d)
                for i in range(ff):
                    a = this.h1[i]
                    this.h1[i] = a / (1 + Math.exp(-a)) * this.h3[i]
                M.matvec(o, P.w2, this.h1, d, ff)
                for i in range(d):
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
        m = Model(model.cfg, model.T)
        lg = m.feed(bytes)
        return Float32Array.from(lg)
    def sample(logits, o):
        V = logits.length
        temp = 0.7 if o.temp == None else o.temp
        if temp <= 0:
            b = 0
            for i in range(1, V):
                if logits[i] > logits[b]:
                    b = i
            return b
        def from_fn(_, i):
            return i
        def compare_a(a, b):
            return logits[b] - logits[a]
        idx = Array.from({"length": V}, from_fn).sort(compare_a)
        kk = Math.min(o.topK or 40, V)
        mx = logits[idx[0]]
        ps = []
        sum = 0
        for i in range(kk):
            p = Math.exp((logits[idx[i]] - mx) / temp)
            ps.push(p)
            sum += p
        cut = kk
        acc = 0
        tp = o.topP or 0.95
        for i in range(kk):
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
    dec = TextDecoder("utf-8", {"fatal": False}) if typeof(TextDecoder) != "undefined" else None
    enc = TextEncoder() if typeof(TextEncoder) != "undefined" else None
    # continue some text. opts: max (bytes), temp, topK, topP, stop (array of strings), onText(text so far), shouldStop()
    async def generate(model, prompt, opts):
        opts = opts or {}
        bytes = Array.from(enc.encode(prompt))
        if bytes.length > model.ctx - 8:
            bytes = bytes.slice(bytes.length - (model.ctx - 8))
        model.reset()
        lg = model.feed(bytes)
        out = []
        max = Math.min(opts.max or 200, model.ctx - bytes.length - 1)
        for i in range(max):
            t = sample(lg, opts)
            out.push(t)
            const text = dec.decode(Uint8Array(out))
            if opts.onText:
                opts.onText(text)
            def any_s(s):
                return text.indexOf(s) >= 0
            if opts.stop and opts.stop.some(any_s):
                break
            if opts.shouldStop and opts.shouldStop():
                break
            if i % 8 == 7:
                def fn_r(r):
                    return setTimeout(r, 0)
                await Promise(fn_r)
            # let the page breathe
            lg = model.step(t)
        let text = dec.decode(Uint8Array(out))
        if opts.stop:
            def each_s(s):
                k = text.indexOf(s)
                if k >= 0:
                    text = text.slice(0, k)
            opts.stop.forEach(each_s)
        return text
    async def load(base):
        base = base or ""
        cfg = await (await fetch(base + "coda-lm.json")).json()
        buf = await (await fetch(base + "coda-lm.bin")).arrayBuffer()
        T = {"layers": []}
        dv = DataView(buf)
        def get(name):
            t = cfg.tensors[name]
            if not t:
                raise Error("missing tensor " + name)
            def reduce_a(a, b):
                return a * b
            n = t.shape.reduce(reduce_a, 1)
            if t.type == "f32":
                const a = Float32Array(n)
                for i in range(n):
                    a[i] = dv.getFloat32(t.offset + i * 4, True)
                return a
            rows = t.shape[0]
            cols = n / rows
            const a = Float32Array(n)
            i8 = Int8Array(buf, t.offset, n)
            for r in range(rows):
                s = dv.getFloat32(t.scaleOffset + r * 4, True)
                for c in range(cols):
                    a[r * cols + c] = i8[r * cols + c] * s
            return a
        T.embed = get("embed")
        T.finalNorm = get("final_norm")
        cfor let l = 0; l < cfg.layers; l += 1:
            T.layers.push({"attnNorm": get("l" + l + ".attn_norm"), "wq": get("l" + l + ".wq"), "wk": get("l" + l + ".wk"), "wv": get("l" + l + ".wv"), "wo": get("l" + l + ".wo"), "ffnNorm": get("l" + l + ".ffn_norm"), "w1": get("l" + l + ".w1"), "w3": get("l" + l + ".w3"), "w2": get("l" + l + ".w2")})
        model = Model(cfg, T)
        # the notebook stores what PyTorch said for one input: the browser must agree, or something is wrong with the export
        if cfg.selfcheck:
            lg = model.feed(cfg.selfcheck.bytes)
            def map_v(v, i):
                return [v, i]
            def compare_a_2(a, b):
                return b[0] - a[0]
            top = Array.from(lg).map(map_v).sort(compare_a_2).slice(0, 5)
            def all_t(t, i):
                return top[i][1] == t[0] and Math.abs(top[i][0] - t[1]) < 0.05
            ok = cfg.selfcheck.top.every(all_t)
            def map_x(x):
                return [x[1], +x[0].toFixed(3)]
            model.selfcheck = {"ok": ok, "got": top.map(map_x), "want": cfg.selfcheck.top}
            model.reset()
        return model
    root.CodaLM = {"Model": Model, "load": load, "generate": generate, "sample": sample, "slowLogits": slowLogits}
fn_root_ms1v(window if typeof(window) != "undefined" else globalThis)
