# radix: js
global onmessage
# Radii Lab worker (Unlicense / CC0): trains and runs a tiny neural language model off the main thread, so the page never lags.
# The model reads the last N words, looks each one up in an embedding table, mixes them in one tanh layer and predicts the next word (the core idea of a language model, kept small).
js("'use strict'")
stopFlag = False
TOK = regex("[A-Za-z0-9À-ɏ]+(?:['’\\-][A-Za-z0-9À-ɏ]+)*|[.,!?;:()\"\\n]", "g")
SIZES = {"tiny": {"V": 600, "d": 16, "h": 32, "cap": 20000}, "small": {"V": 1200, "d": 24, "h": 64, "cap": 16000}, "medium": {"V": 2500, "d": 32, "h": 96, "cap": 12000}}
def tokenize(text):
    return String(text).replace(regex("\\r", "g"), "").replace(regex("\\n{2,}", "g"), "\n").toLowerCase().match(TOK) or []
def rnd(n, s):
    a = new Float32Array(n)
    cfor let i = 0; i < n; i += 1:
        a[i] = ((Math.random() * 2) - 1) * s
    return a
def build(text, size, N):
    cfg = SIZES[size] or SIZES.small
    toks = tokenize(text)
    freq = new Map()
    toks.forEach(lambda t: freq.set(t, (freq.get(t) or 0) + 1))
    vocab = ["<s>", "<unk>", *[*freq.entries()].sort(lambda a, b: b[1] - a[1]).slice(0, cfg.V - 2).map(lambda x: x[0])]
    idx = new Map(vocab.map(lambda w, i: [w, i]))
    V = vocab.length
    d = cfg.d
    h = cfg.h
    return {"cfg": {"N": N, "d": d, "h": h, "V": V, "size": size}, "vocab": vocab, "idx": idx, "toks": toks, "E": rnd(V * d, 0.3), "W1": rnd((N * d) * h, Math.sqrt(1 / (N * d))), "b1": new Float32Array(h), "W2": rnd(h * V, Math.sqrt(1 / h)), "b2": new Float32Array(V), "loss": []}
def step(m, ctx, y, lr, buf):
    js(r"""const { N, d, h, V } = m.cfg, E = m.E, W1 = m.W1, b1 = m.b1, W2 = m.W2, b2 = m.b2, x = buf.x, a = buf.a, lg = buf.lg, da = buf.da, dx = buf.dx, ND = N * d;""")
    declare N, d, h, V, E, W1, b1, W2, b2, x, a, lg, da, dx, ND
    cfor let j = 0; j < N; j += 1:
        const o = ctx[j] * d
        cfor let k = 0; k < d; k += 1:
            x[(j * d) + k] = E[o + k]
    cfor let j = 0; j < h; j += 1:
        let s = b1[j]
        cfor let i = 0; i < ND; i += 1:
            s += x[i] * W1[(i * h) + j]
        a[j] = Math.tanh(s)
    cfor let v = 0; v < V; v += 1:
        lg[v] = b2[v]
    cfor let j = 0; j < h; j += 1:
        const aj = a[j]
        const o = j * V
        cfor let v = 0; v < V; v += 1:
            lg[v] += aj * W2[o + v]
    mx = -1e9
    cfor let v = 0; v < V; v += 1:
        if lg[v] > mx:
            mx = lg[v]
    z = 0
    cfor let v = 0; v < V; v += 1:
        lg[v] = Math.exp(lg[v] - mx)
        z += lg[v]
    loss = -Math.log(Math.max(1e-9, lg[y] / z))
    cfor let v = 0; v < V; v += 1:
        lg[v] /= z
    lg[y] -= 1
    cfor let j = 0; j < h; j += 1:
        const o = j * V
        let s = 0
        cfor let v = 0; v < V; v += 1:
            s += W2[o + v] * lg[v]
            W2[o + v] -= (lr * a[j]) * lg[v]
        da[j] = s * (1 - (a[j] * a[j]))
    cfor let v = 0; v < V; v += 1:
        b2[v] -= lr * lg[v]
    dx.fill(0)
    cfor let i = 0; i < ND; i += 1:
        const o = i * h
        let s = 0
        cfor let j = 0; j < h; j += 1:
            s += W1[o + j] * da[j]
            W1[o + j] -= (lr * x[i]) * da[j]
        dx[i] = s
    cfor let j = 0; j < h; j += 1:
        b1[j] -= lr * da[j]
    cfor let j = 0; j < N; j += 1:
        const o = ctx[j] * d
        cfor let k = 0; k < d; k += 1:
            E[o + k] -= lr * dx[(j * d) + k]
    return loss
def forwardProbs(m, ctx):
    js(r"""const { N, d, h, V } = m.cfg, x = new Float32Array(N * d), a = new Float32Array(h), lg = new Float32Array(V);""")
    declare N, d, h, V, x, a, lg
    cfor let j = 0; j < N; j += 1:
        const o = ctx[j] * d
        cfor let k = 0; k < d; k += 1:
            x[(j * d) + k] = m.E[o + k]
    cfor let j = 0; j < h; j += 1:
        let s = m.b1[j]
        cfor let i = 0; i < (N * d); i += 1:
            s += x[i] * m.W1[(i * h) + j]
        a[j] = Math.tanh(s)
    cfor let v = 0; v < V; v += 1:
        lg[v] = m.b2[v]
    cfor let j = 0; j < h; j += 1:
        const o = j * V
        cfor let v = 0; v < V; v += 1:
            lg[v] += a[j] * m.W2[o + v]
    return lg
def detok(ws):
    out = ""
    cap = True
    @arrow
    def _cbxaoo_1(w):
        if (w == "<s>") or (w == "<unk>"):
            return
        if w == "\n":
            out += "\n"
            cap = True
            return
        if regex("^[.,!?;:)]$", "").test(w):
            out = out.replace(regex("\\s+$", ""), "") + w
            if regex("[.!?]", "").test(w):
                cap = True
            return
        if (w == "(") or (w == "\""):
            out += (" " if (out and (not regex("\\s$", "").test(out))) else "") + w
            return
        t = "I" if (w == "i") else w.replace(regex("^i'", ""), "I'")
        if cap:
            t = t[0].toUpperCase() + t.slice(1)
            cap = False
        out += (" " if (out and (not regex("[\\s(\"]$", "").test(out))) else "") + t
    ws.forEach(_cbxaoo_1)
    return out.trim()
def generate(m, prompt, n, temp, topk):
    N = m.cfg.N
    idx = new Map(m.vocab.map(lambda w, i: [w, i]))
    ids = []
    cfor let i = 0; i < N; i += 1:
        ids.push(0)
    tokenize(prompt).forEach(lambda t: ids.push(idx.get(t) if idx.has(t) else 1))
    out = tokenize(prompt).map(lambda t: t)
    recent = []
    sentences = 0
    cfor let s = 0; s < n; s += 1:
        const lg = forwardProbs(m, ids.slice(-N))
        const V = lg.length
        cfor let v = 0; v < V; v += 1:
            lg[v] /= Math.max(0.05, temp)
        lg[0] = -1e9
        lg[1] = -1e9
        @arrow
        def _cbxaoo_2(r):
            lg[r] -= 1.2
        recent.slice(-12).forEach(_cbxaoo_2)
        const cand = []
        cfor let v = 0; v < V; v += 1:
            cand.push(v)
        cand.sort(lambda a, b: lg[b] - lg[a])
        const top = cand.slice(0, Math.max(2, topk))
        let mx = lg[top[0]]
        let z = 0
        @arrow
        def _cbxaoo_3(v):
            p = Math.exp(lg[v] - mx)
            z += p
            return p
        const pr = top.map(_cbxaoo_3)
        let r = Math.random() * z
        let pick = top[0]
        cfor let i = 0; i < top.length; i += 1:
            r -= pr[i]
            if r <= 0:
                pick = top[i]
                break
        ids.push(pick)
        recent.push(pick)
        const w = m.vocab[pick]
        out.push(w)
        if regex("^[.!?]$", "").test(w):
            sentences += 1
            if (sentences >= 3) and (s > (n * 0.6)):
                break
    return detok(out)
def sample(m):
    try:
        return generate(m, "", 22, 0.8, 8)
    except Exception as e:
        return ""
async def train(msg):
    stopFlag = False
    N = 4
    m = hydrate(msg.model) if msg.model else build(msg.text, msg.size, N)
    if not m.toks:
        m.toks = tokenize(msg.text)
    ids = []
    cfor let i = 0; i < N; i += 1:
        ids.push(0)
    m.toks.forEach(lambda t: ids.push(m.idx.get(t) if m.idx.has(t) else 1))
    total = ids.length - N
    if total < 50:
        postMessage({"t": "error", "error": "That is too little text to learn from. Add a few paragraphs (at least a few hundred words)!"})
        return
    cap = Math.min(total, (SIZES[m.cfg.size] or SIZES.small).cap)
    epochs = msg.epochs
    buf = {"x": new Float32Array(N * m.cfg.d), "a": new Float32Array(m.cfg.h), "lg": new Float32Array(m.cfg.V), "da": new Float32Array(m.cfg.h), "dx": new Float32Array(N * m.cfg.d)}
    t0 = Date.now()
    base = msg.lr or 0.06
    cfor let ep = 0; (ep < epochs) and (not stopFlag); ep += 1:
        const lr = (base * (1 - (ep / (epochs * 1.15)))) + 0.006
        let sum = 0
        let cnt = 0
        const ctx = new Int32Array(N)
        cfor let s = 0; (s < cap) and (not stopFlag); s += 1:
            const i = N + Math.floor(Math.random() * total)
            cfor let j = 0; j < N; j += 1:
                ctx[j] = ids[(i - N) + j]
            sum += step(m, ctx, ids[i], lr, buf)
            cnt += 1
            if (s % 400) == 399:
                if (Date.now() - t0) > 250:
                    postMessage({"t": "prog", "epoch": ep + 1, "epochs": epochs, "pct": (ep + (s / cap)) / epochs, "loss": sum / cnt})
                    t0 = Date.now()
                await new Promise(lambda r: setTimeout(r, 0))
        if cnt:
            m.loss.push(sum / cnt)
            postMessage({"t": "prog", "epoch": ep + 1, "epochs": epochs, "pct": (ep + 1) / epochs, "loss": sum / cnt, "sample": sample(m), "epochDone": True})
    postMessage({"t": "done", "model": pack(m), "stopped": stopFlag}, [m.E.buffer, m.W1.buffer, m.b1.buffer, m.W2.buffer, m.b2.buffer].filter(lambda b, i, a: a.indexOf(b) == i))
def pack(m):
    return {"cfg": m.cfg, "vocab": m.vocab, "E": m.E, "W1": m.W1, "b1": m.b1, "W2": m.W2, "b2": m.b2, "loss": m.loss}
def hydrate(p):
    m = Object.assign({}, p)
    m.idx = new Map(p.vocab.map(lambda w, i: [w, i]))
    m.E = new Float32Array(p.E)
    m.W1 = new Float32Array(p.W1)
    m.b1 = new Float32Array(p.b1)
    m.W2 = new Float32Array(p.W2)
    m.b2 = new Float32Array(p.b2)
    m.loss = (p.loss or []).slice()
    return m
@arrow
def _cbxaoo_4(ev):
    m = ev.data
    if m.t == "train":
        train(m).catch(lambda e: postMessage({"t": "error", "error": String((e and e.message) or e)}))
    elif m.t == "stop":
        stopFlag = True
    elif m.t == "gen":
        try:
            postMessage({"t": "gen", "id": m.id, "text": generate(hydrate(m.model), m.prompt or "", m.n or 40, m.temp or 0.8, m.topk or 8)})
        except Exception as e:
            postMessage({"t": "gen", "id": m.id, "text": "", "error": String(e)})
    elif m.t == "ppl":
        try:
            const mm = hydrate(m.model)
            postMessage({"t": "ppl", "ppl": Math.exp(mm.loss[mm.loss.length - 1] or 0)})
        except Exception as e:
            # none
            pass
onmessage = _cbxaoo_4
