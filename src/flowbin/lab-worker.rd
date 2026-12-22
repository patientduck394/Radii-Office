# radix: js strict
global onmessage
# Radii Lab worker (Unlicense / CC0): trains and runs a tiny neural language model off the main thread, so the page never lags.
# The model reads the last N words, looks each one up in an embedding table, mixes them in one tanh layer and predicts the next word (the core idea of a language model, kept small).
stopFlag = False
TOK = regex("[A-Za-z0-9À-ɏ]+(?:['’\\-][A-Za-z0-9À-ɏ]+)*|[.,!?;:()\"\\n]", "g")
SIZES = {"tiny": {"V": 600, "d": 16, "h": 32, "cap": 20000}, "small": {"V": 1200, "d": 24, "h": 64, "cap": 16000}, "medium": {"V": 2500, "d": 32, "h": 96, "cap": 12000}}
def tokenize(text):
    return String(text).replace(regex(r"\r", "g"), "").replace(regex(r"\n{2,}", "g"), "\n").toLowerCase().match(TOK) or []
def rnd(n, s):
    a = Float32Array(n)
    for i in range(n):
        a[i] = (Math.random() * 2 - 1) * s
    return a
def build(text, size, N):
    cfg = SIZES[size] or SIZES.small
    toks = tokenize(text)
    freq = Map()
    def each_t(t):
        return freq.set(t, (freq.get(t) or 0) + 1)
    toks.forEach(each_t)
    def compare_a(a, b):
        return b[1] - a[1]
    def map_x(x):
        return x[0]
    def map_w(w, i):
        return [w, i]
    vocab = ["<s>", "<unk>", *[*freq.entries()].sort(compare_a).slice(0, cfg.V - 2).map(map_x)]
    idx = Map(vocab.map(map_w))
    V = vocab.length
    d = cfg.d
    h = cfg.h
    return {"cfg": {"N": N, "d": d, "h": h, "V": V, "size": size}, "vocab": vocab, "idx": idx, "toks": toks, "E": rnd(V * d, 0.3), "W1": rnd(N * d * h, Math.sqrt(1 / (N * d))), "b1": Float32Array(h), "W2": rnd(h * V, Math.sqrt(1 / h)), "b2": Float32Array(V), "loss": []}
def step(m, ctx, y, lr, buf):
    js(r"""const { N, d, h, V } = m.cfg, E = m.E, W1 = m.W1, b1 = m.b1, W2 = m.W2, b2 = m.b2, x = buf.x, a = buf.a, lg = buf.lg, da = buf.da, dx = buf.dx, ND = N * d;""")
    declare N, d, h, V, E, W1, b1, W2, b2, x, a, lg, da, dx, ND
    for j in range(N):
        const o = ctx[j] * d
        for k in range(d):
            x[j * d + k] = E[o + k]
    for j in range(h):
        let s = b1[j]
        for i in range(ND):
            s += x[i] * W1[i * h + j]
        a[j] = Math.tanh(s)
    for v in range(V):
        lg[v] = b2[v]
    for j in range(h):
        aj = a[j]
        const o = j * V
        for v in range(V):
            lg[v] += aj * W2[o + v]
    mx = -1e9
    for v in range(V):
        if lg[v] > mx:
            mx = lg[v]
    z = 0
    for v in range(V):
        lg[v] = Math.exp(lg[v] - mx)
        z += lg[v]
    loss = -Math.log(Math.max(1e-9, lg[y] / z))
    for v in range(V):
        lg[v] /= z
    lg[y] -= 1
    for j in range(h):
        const o = j * V
        let s = 0
        for v in range(V):
            s += W2[o + v] * lg[v]
            W2[o + v] -= lr * a[j] * lg[v]
        da[j] = s * (1 - a[j] * a[j])
    for v in range(V):
        b2[v] -= lr * lg[v]
    dx.fill(0)
    for i in range(ND):
        const o = i * h
        let s = 0
        for j in range(h):
            s += W1[o + j] * da[j]
            W1[o + j] -= lr * x[i] * da[j]
        dx[i] = s
    for j in range(h):
        b1[j] -= lr * da[j]
    for j in range(N):
        const o = ctx[j] * d
        for k in range(d):
            E[o + k] -= lr * dx[j * d + k]
    return loss
def forwardProbs(m, ctx):
    js(r"""const { N, d, h, V } = m.cfg, x = new Float32Array(N * d), a = new Float32Array(h), lg = new Float32Array(V);""")
    declare N, d, h, V, x, a, lg
    for j in range(N):
        const o = ctx[j] * d
        for k in range(d):
            x[j * d + k] = m.E[o + k]
    for j in range(h):
        s = m.b1[j]
        cfor let i = 0; i < N * d; i += 1:
            s += x[i] * m.W1[i * h + j]
        a[j] = Math.tanh(s)
    for v in range(V):
        lg[v] = m.b2[v]
    for j in range(h):
        const o = j * V
        for v in range(V):
            lg[v] += a[j] * m.W2[o + v]
    return lg
def detok(ws):
    out = ""
    cap = True
    def each_w(w):
        if w == "<s>" or w == "<unk>":
            return
        if w == "\n":
            out += "\n"
            cap = True
            return
        if regex(r"^[.,!?;:)]$", "").test(w):
            out = out.replace(regex(r"\s+$", ""), "") + w
            if regex(r"[.!?]", "").test(w):
                cap = True
            return
        if w == "(" or w == "\"":
            out += (" " if out and not regex(r"\s$", "").test(out) else "") + w
            return
        t = "I" if w == "i" else w.replace(regex(r"^i'", ""), "I'")
        if cap:
            t = t[0].toUpperCase() + t.slice(1)
            cap = False
        out += (" " if out and not regex(r'[\s("]$', "").test(out) else "") + t
    ws.forEach(each_w)
    return out.trim()
def generate(m, prompt, n, temp, topk):
    def map_w_2(w, i):
        return [w, i]
    N = m.cfg.N
    idx = Map(m.vocab.map(map_w_2))
    ids = []
    for i in range(N):
        ids.push(0)
    def each_t_2(t):
        return ids.push(idx.get(t) if idx.has(t) else 1)
    tokenize(prompt).forEach(each_t_2)
    def map_t(t):
        return t
    out = tokenize(prompt).map(map_t)
    recent = []
    sentences = 0
    for s in range(n):
        const lg = forwardProbs(m, ids.slice(-N))
        V = lg.length
        for v in range(V):
            lg[v] /= Math.max(0.05, temp)
        lg[0] = -1e9
        lg[1] = -1e9
        def each_r(r):
            lg[r] -= 1.2
        recent.slice(-12).forEach(each_r)
        cand = []
        for v in range(V):
            cand.push(v)
        def compare_a_2(a, b):
            return lg[b] - lg[a]
        cand.sort(compare_a_2)
        top = cand.slice(0, Math.max(2, topk))
        let mx = lg[top[0]]
        let z = 0
        def map_v(v):
            p = Math.exp(lg[v] - mx)
            z += p
            return p
        pr = top.map(map_v)
        let r = Math.random() * z
        pick = top[0]
        for i in range(top.length):
            r -= pr[i]
            if r <= 0:
                pick = top[i]
                break
        ids.push(pick)
        recent.push(pick)
        const w = m.vocab[pick]
        out.push(w)
        if regex(r"^[.!?]$", "").test(w):
            sentences += 1
            if sentences >= 3 and s > n * 0.6:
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
    for i in range(N):
        ids.push(0)
    def each_t_3(t):
        return ids.push(m.idx.get(t) if m.idx.has(t) else 1)
    m.toks.forEach(each_t_3)
    total = ids.length - N
    if total < 50:
        postMessage({"t": "error", "error": "That is too little text to learn from. Add a few paragraphs (at least a few hundred words)!"})
        return
    cap = Math.min(total, (SIZES[m.cfg.size] or SIZES.small).cap)
    epochs = msg.epochs
    buf = {"x": Float32Array(N * m.cfg.d), "a": Float32Array(m.cfg.h), "lg": Float32Array(m.cfg.V), "da": Float32Array(m.cfg.h), "dx": Float32Array(N * m.cfg.d)}
    t0 = Date.now()
    base = msg.lr or 0.06
    cfor let ep = 0; ep < epochs and not stopFlag; ep += 1:
        lr = base * (1 - ep / (epochs * 1.15)) + 0.006
        sum = 0
        cnt = 0
        ctx = Int32Array(N)
        cfor let s = 0; s < cap and not stopFlag; s += 1:
            const i = N + Math.floor(Math.random() * total)
            for j in range(N):
                ctx[j] = ids[i - N + j]
            sum += step(m, ctx, ids[i], lr, buf)
            cnt += 1
            if s % 400 == 399:
                if Date.now() - t0 > 250:
                    postMessage({"t": "prog", "epoch": ep + 1, "epochs": epochs, "pct": (ep + s / cap) / epochs, "loss": sum / cnt})
                    t0 = Date.now()
                def fn_r(r):
                    return setTimeout(r, 0)
                await Promise(fn_r)
        if cnt:
            m.loss.push(sum / cnt)
            postMessage({"t": "prog", "epoch": ep + 1, "epochs": epochs, "pct": (ep + 1) / epochs, "loss": sum / cnt, "sample": sample(m), "epochDone": True})
    def keep_b(b, i, a):
        return a.indexOf(b) == i
    postMessage({"t": "done", "model": pack(m), "stopped": stopFlag}, [m.E.buffer, m.W1.buffer, m.b1.buffer, m.W2.buffer, m.b2.buffer].filter(keep_b))
def pack(m):
    return {"cfg": m.cfg, "vocab": m.vocab, "E": m.E, "W1": m.W1, "b1": m.b1, "W2": m.W2, "b2": m.b2, "loss": m.loss}
def hydrate(p):
    m = Object.assign({}, p)
    def map_w_3(w, i):
        return [w, i]
    m.idx = Map(p.vocab.map(map_w_3))
    m.E = Float32Array(p.E)
    m.W1 = Float32Array(p.W1)
    m.b1 = Float32Array(p.b1)
    m.W2 = Float32Array(p.W2)
    m.b2 = Float32Array(p.b2)
    m.loss = (p.loss or []).slice()
    return m
def onmessage_xaoo(ev):
    m = ev.data
    if m.t == "train":
        def on_error(e):
            return postMessage({"t": "error", "error": String(e and e.message or e)})
        train(m).catch(on_error)
    elif m.t == "stop":
        stopFlag = True
    elif m.t == "gen":
        try:
            postMessage({"t": "gen", "id": m.id, "text": generate(hydrate(m.model), m.prompt or "", m.n or 40, m.temp or 0.8, m.topk or 8)})
        except Exception as e:
            postMessage({"t": "gen", "id": m.id, "text": "", "error": String(e)})
    elif m.t == "ppl":
        try:
            mm = hydrate(m.model)
            postMessage({"t": "ppl", "ppl": Math.exp(mm.loss[mm.loss.length - 1] or 0)})
        except Exception as e:
            # none
            pass
onmessage = onmessage_xaoo
