# radix: js strict wrap
# Radii Lab (Unlicense / CC0): create, train and use your own small AI in the browser. Training runs in lab-worker.js. Models live in IndexedDB.
def $(id):
    return document.getElementById(id)
SIZES = {"tiny": ["Tiny", "about 20k numbers, learns in seconds, best for short phrases"], "small": ["Small", "about 100k numbers, a good start (about a minute)"], "medium": ["Medium", "about 300k numbers, remembers more, slower to train"]}
size = "small"
current = None
worker = None
busy = False
corpus = ""
sents = []
mode = "write"
genId = 0
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex(r'[&<>"]', "g"), replace_c)
# ---------- storage ----------
def DB():
    def fn_ok(ok, no):
        r = indexedDB.open("radii-lab", 1)
        def onupgradeneeded_2():
            return r.result.createObjectStore("models", {"keyPath": "id"})
        r.onupgradeneeded = onupgradeneeded_2
        def onsuccess_2():
            return ok(r.result)
        r.onsuccess = onsuccess_2
        def onerror_2():
            return no(r.error)
        r.onerror = onerror_2
    return Promise(fn_ok)
async def tx(mode_, fn):
    db = await DB()
    def fn_ok_2(ok, no):
        t = db.transaction("models", mode_)
        s = t.objectStore("models")
        r = fn(s)
        def oncomplete_2():
            return ok(r and r.result)
        t.oncomplete = oncomplete_2
        def onerror_3():
            return no(t.error)
        t.onerror = onerror_3
    return Promise(fn_ok_2)
def all():
    def tx_fn_s(s):
        return s.getAll()
    return tx("readonly", tx_fn_s)
def put(m):
    def tx_fn_s_2(s):
        return s.put(m)
    return tx("readwrite", tx_fn_s_2)
def rem(id):
    def tx_fn_s_3(s):
        return s.delete(id)
    return tx("readwrite", tx_fn_s_3)
# ---------- text ----------
def tokensOf(t):
    return String(t).toLowerCase().match(regex(r"[a-z0-9À-ɏ]+(?:['’\-][a-z0-9À-ɏ]+)*", "g")) or []
def sentencesOf(text):
    out = []
    def each_p(p):
        def each_s(s):
            s = s.trim().replace(regex(r"\s+", "g"), " ")
            if s.split(" ").length >= 4 and s.length < 400:
                out.push(s)
        return p.split(regex(r"(?<=[.!?])\s+", "")).forEach(each_s)
    String(text).replace(regex(r"\r", "g"), "").split(regex(r"\n+", "")).forEach(each_p)
    return out.slice(0, 4000)
def clean(t):
    return String(t).replace(regex(r"```[\s\S]*?```", "g"), " ").replace(regex(r"#[A-Z]{1,2}#([^#\n]*)#", "g"), "$1").replace(regex(r"^#{1,6}\s+", "gm"), "").replace(regex(r"[*_`>]", "g"), "").replace(regex(r"\[([^\]]+)\]\([^)]+\)", "g"), "$1")
def stats():
    t = tokensOf($("data").value)
    v = Set(t)
    $("stats").innerHTML = "<span><b>" + t.length.toLocaleString() + "</b> words</span><span><b>" + v.size.toLocaleString() + "</b> different</span><span>" + ("add more text for a better AI" if t.length < 300 else ("a good start" if t.length < 3000 else "plenty to learn from")) + "</span>"
# ---------- the worker ----------
def startWorker():
    if worker:
        return worker
    worker = Worker("lab-worker.js?v=20261219p")
    worker.onmessage = onMsg
    def onerror_4(e):
        $("err").textContent = "The worker stopped: " + (e.message or "unknown")
        busy = False
        ui()
    worker.onerror = onerror_4
    return worker
pending = {}
def onMsg(ev):
    m = ev.data
    if m.t == "prog":
        $("pbar").style.width = Math.round(m.pct * 100) + "%"
        $("pmsg").textContent = "Pass " + m.epoch + " of " + m.epochs + ", error " + m.loss.toFixed(2) + (". It says: \"" + m.sample + "\"" if m.sample else "")
        if m.epochDone:
            chartPush(m.loss)
    elif m.t == "done":
        busy = False
        mod = m.model
        current = Object.assign(current or {}, {"cfg": mod.cfg, "vocab": mod.vocab, "E": mod.E, "W1": mod.W1, "b1": mod.b1, "W2": mod.W2, "b2": mod.b2, "loss": mod.loss, "updated": Date.now(), "sents": sentencesOf(clean($("data").value)), "name": $("name").value.trim() or "My AI"})
        if not current.id:
            current.id = "m" + Date.now().toString(36)
            current.created = Date.now()
        def then_2():
            $("models").value = current.id
            ui()
        put(current).then(refreshList).then(then_2)
        $("pbar").style.width = "100%"
        $("pmsg").textContent = ("Stopped and saved." if m.stopped else "Done and saved!") + " Try it on the right!"
        ui()
        drawChart()
    elif m.t == "error":
        busy = False
        $("err").textContent = m.error
        ui()
    elif m.t == "gen":
        f = pending[m.id]
        if f:
            del pending[m.id]
            f(m.text)
# ---------- the chart of errors ----------
hist = []
def chartPush(v):
    hist.push(v)
    drawChart()
def drawChart():
    c = $("chart")
    x = c.getContext("2d")
    W = c.width
    H = c.height
    x.clearRect(0, 0, W, H)
    d = hist if hist.length else current and current.loss or []
    if d.length < 2:
        x.fillStyle = "#8c8c8c"
        x.font = "13px sans-serif"
        x.fillText("The learning curve appears here while it trains", 12, H / 2)
        return
    mx = Math.max.apply(0, d)
    mn = Math.min.apply(0, d)
    x.strokeStyle = "#6fd42f"
    x.lineWidth = 2
    x.beginPath()
    def each_v(v, i):
        px = 12 + i / (d.length - 1) * (W - 24)
        py = 12 + (1 - (v - mn) / Math.max(1e-6, mx - mn)) * (H - 24)
        x.lineTo(px, py) if i else x.moveTo(px, py)
    d.forEach(each_v)
    x.stroke()
    x.fillStyle = "#8c8c8c"
    x.font = "12px sans-serif"
    x.fillText("error " + d[0].toFixed(2) + " to " + d[d.length - 1].toFixed(2) + " (lower is better)", 12, 14)
# ---------- training ----------
def train(more):
    text = clean($("data").value)
    if tokensOf(text).length < 150:
        $("err").textContent = "Add at least a few hundred words first!"
        return
    $("err").textContent = ""
    busy = True
    hist = (current.loss or []).slice() if more and current else []
    ui()
    if not more:
        current = {"name": $("name").value.trim() or "My AI"}
    msg = {"t": "train", "text": text, "size": size, "epochs": +$("epochs").value, "lr": 0.03 if more else 0.06}
    if more and current and current.E:
        msg.model = {"cfg": current.cfg, "vocab": current.vocab, "E": current.E, "W1": current.W1, "b1": current.b1, "W2": current.W2, "b2": current.b2, "loss": current.loss}
    startWorker().postMessage(msg)
# ---------- using the model ----------
def idfRank(q):
    if not current or not current.sents:
        return []
    def keep_w(w):
        return w.length > 2
    qt = tokensOf(q).filter(keep_w)
    if not qt.length:
        return []
    df = {}
    def map_s(s):
        st = Set(tokensOf(s))
        def each_w(w):
            df[w] = (df[w] or 0) + 1
        st.forEach(each_w)
        return st
    sets = current.sents.map(map_s)
    n = sets.length
    def map_st(st, i):
        sc = 0
        hit = 0
        def each_w_2(w):
            def any_x(x):
                return x.startsWith(w.slice(0, 5)) and w.length > 4
            if st.has(w) or [*st].some(any_x):
                sc += Math.log(1 + n / (1 + (df[w] or 0)))
                hit += 1
        qt.forEach(each_w_2)
        return {"i": i, "sc": sc / Math.sqrt(Math.max(5, st.size)) * (0.6 + 0.4 * hit / qt.length), "hit": hit}
    def keep_r(r):
        return r.hit
    def compare_a(a, b):
        return b.sc - a.sc
    return sets.map(map_st).filter(keep_r).sort(compare_a)
def gen(prompt, n, temp):
    def fn_ok_3(ok):
        id = (++genId)
        pending[id] = ok
        startWorker().postMessage({"t": "gen", "id": id, "model": {"cfg": current.cfg, "vocab": current.vocab, "E": current.E, "W1": current.W1, "b1": current.b1, "W2": current.W2, "b2": current.b2, "loss": current.loss}, "prompt": prompt, "n": n, "temp": temp, "topk": 8})
    return Promise(fn_ok_3)
async def go():
    if not current or not current.E:
        return
    p = $("prompt").value.trim()
    n = +$("len").value
    t = +$("temp").value
    $("go").disabled = True
    $("out").innerHTML = "<span class=\"muted\">Thinking...</span>"
    if mode == "ask":
        r = idfRank(p)
        if r.length and r[0].hit >= 1:
            def map_x(x):
                return esc(current.sents[x.i])
            top = r.slice(0, 2).map(map_x)
            $("out").innerHTML = "<span class=\"q\">From what you taught it:</span>\n<em>" + top.join("\n\n") + "</em>"
        else:
            const g = await gen(p.replace(regex(r"\?+$", ""), ""), Math.min(n, 30), t)
            $("out").innerHTML = "<span class=\"q\">I could not find that in my text, so I will make something up:</span>\n" + esc(g)
    else:
        const g = await gen(p, n, t)
        $("out").innerHTML = "<span class=\"q\">" + esc(p) + "</span> " + esc(g.slice(p.length).trimStart() or g)
    $("go").disabled = False
# ---------- the model list and the page ----------
async def refreshList():
    ms = await all() or []
    def compare_a_2(a, b):
        return b.updated - a.updated
    ms.sort(compare_a_2)
    def map_m(m):
        return "<option value=\"" + m.id + "\">" + esc(m.name) + "</option>"
    $("models").innerHTML = "<option value=\"\">New model</option>" + ms.map(map_m).join("")
    return ms
async def load(id):
    if not id:
        current = None
        hist = []
        $("name").value = "My first AI"
        $("pbar").style.width = "0"
        $("pmsg").textContent = "Not trained yet."
        ui()
        drawChart()
        return
    ms = await all()
    def find_x(x):
        return x.id == id
    m = ms.find(find_x)
    if not m:
        return
    current = m
    hist = []
    $("name").value = m.name
    size = m.cfg.size or "small"
    sizeUi()
    $("pmsg").textContent = "Loaded. You can try it or train it more."
    $("pbar").style.width = "100%"
    if not $("data").value and m.sents:
        $("data").placeholder = "Add the text again to train this model more (the model itself is saved)."
    ui()
    drawChart()
def sizeUi():
    def each_b(b):
        return b.classList.toggle("on", b.dataset.v == size)
    document.querySelectorAll("#size button").forEach(each_b)
    $("sizeNote").textContent = SIZES[size][0] + ": " + SIZES[size][1]
def ui():
    has = not not (current and current.E)
    $("train").disabled = busy
    $("stop").disabled = not busy
    $("more").disabled = busy or not has
    $("go").disabled = busy or not has
    $("export").disabled = not has
    $("del").disabled = not has or not current.id
    params = current.cfg.V * current.cfg.d + current.cfg.N * current.cfg.d * current.cfg.h + current.cfg.h * current.cfg.V if has else 0
    $("info").innerHTML = "<span><b>" + esc(current.name) + "</b></span><span><b>" + params.toLocaleString() + "</b> numbers</span><span><b>" + Math.round(params * 4 / 1024) + " KB</b></span><span><b>" + current.cfg.V + "</b> words known</span>" if has else "<span>No model yet</span>"
    $("go").textContent = "Ask" if mode == "ask" else "Write"
def b64(buf):
    u = Uint8Array(buf.buffer or buf)
    s = ""
    for i in range(0, u.length, 8192):
        s += String.fromCharCode.apply(0, u.subarray(i, i + 8192))
    return btoa(s)
def unb64(s):
    b = atob(s)
    u = Uint8Array(b.length)
    for i in range(b.length):
        u[i] = b.charCodeAt(i)
    return Float32Array(u.buffer)
def exportModel():
    m = current
    o = {"format": "radii-lab", "v": 1, "name": m.name, "cfg": m.cfg, "vocab": m.vocab, "loss": m.loss, "sents": m.sents or [], "E": b64(m.E), "W1": b64(m.W1), "b1": b64(m.b1), "W2": b64(m.W2), "b2": b64(m.b2)}
    a = document.createElement("a")
    a.href = URL.createObjectURL(Blob([JSON.stringify(o)], {"type": "application/json"}))
    a.download = (m.name or "ai").replace(regex(r"[^\w -]+", "g"), "") + ".rlab.json"
    document.body.appendChild(a)
    a.click()
    a.remove()
def importModel(file):
    fr = FileReader()
    def onload_2():
        try:
            o = JSON.parse(fr.result)
            if o.format != "radii-lab":
                raise Error("not a model")
            current = {"id": "m" + Date.now().toString(36), "created": Date.now(), "updated": Date.now(), "name": o.name or "Imported AI", "cfg": o.cfg, "vocab": o.vocab, "loss": o.loss or [], "sents": o.sents or [], "E": unb64(o.E), "W1": unb64(o.W1), "b1": unb64(o.b1), "W2": unb64(o.W2), "b2": unb64(o.b2)}
            def then_3():
                $("models").value = current.id
                $("name").value = current.name
                ui()
                drawChart()
            put(current).then(refreshList).then(then_3)
        except Exception as e:
            $("err").textContent = "That file is not a Lab model."
    fr.onload = onload_2
    fr.readAsText(file)
# wiring
$("data").addEventListener("input", stats)
def each_b_2(b):
    def on_click():
        size = b.dataset.v
        sizeUi()
    return b.addEventListener("click", on_click)
document.querySelectorAll("#size button").forEach(each_b_2)
def on_input(e):
    $("epv").textContent = e.target.value
$("epochs").addEventListener("input", on_input)
def on_input_2(e):
    $("tv").textContent = e.target.value
$("temp").addEventListener("input", on_input_2)
def on_input_3(e):
    $("lv").textContent = e.target.value
$("len").addEventListener("input", on_input_3)
def on_click_2():
    return train(False)
$("train").addEventListener("click", on_click_2)
def on_click_3():
    return train(True)
$("more").addEventListener("click", on_click_3)
def on_click_4():
    return worker and worker.postMessage({"t": "stop"})
$("stop").addEventListener("click", on_click_4)
def on_click_5():
    $("data").value = ""
    stats()
$("clear").addEventListener("click", on_click_5)
def on_click_6():
    return $("fileIn").click()
$("files").addEventListener("click", on_click_6)
async def on_change(e):
    t = ""
    for f in e.target.files:
        t += "\n\n" + await f.text()
    $("data").value = ($("data").value + t).trim()
    stats()
    e.target.value = ""
$("fileIn").addEventListener("change", on_change)
def on_click_7():
    try:
        ws = JSON.parse(localStorage.getItem("flowbin_workspace_v1") or "null")
        def keep_p(p):
            return p.type == "page" and not p.trashed and p.body
        ps = Object.values(ws.pages).filter(keep_p) if ws and ws.pages else []
        if not ps.length:
            $("err").textContent = "No Flowbin pages were found on this address."
            return
        def map_p(p):
            return p.title + ".\n" + clean(p.body)
        $("data").value = ($("data").value + "\n\n" + ps.map(map_p).join("\n\n")).trim()
        stats()
    except Exception as e:
        $("err").textContent = "Could not read your pages."
$("pages").addEventListener("click", on_click_7)
async def on_click_8():
    try:
        j = await (await fetch("libfacts.json?v=20261214b")).json()
        def map_x_2(x):
            return x.a
        $("data").value = ($("data").value + "\n\n" + j.items.map(map_x_2).join("\n")).trim()
        stats()
    except Exception as e:
        $("err").textContent = "Could not load the fact shelf."
$("shelf").addEventListener("click", on_click_8)
def on_click_9(e):
    b = e.target.closest("button")
    if not b:
        return
    mode = b.dataset.t
    def each_x(x):
        return x.classList.toggle("on", x == b)
    document.querySelectorAll("#tabs button").forEach(each_x)
    $("prompt").placeholder = "What is a bear?" if mode == "ask" else "Once upon a time"
    ui()
$("tabs").addEventListener("click", on_click_9)
$("go").addEventListener("click", go)
def on_keydown(e):
    if e.key == "Enter" and not $("go").disabled:
        go()
$("prompt").addEventListener("keydown", on_keydown)
def on_click_10():
    navigator.clipboard and navigator.clipboard.writeText($("out").textContent)
$("copy").addEventListener("click", on_click_10)
def on_change_2(e):
    return load(e.target.value)
$("models").addEventListener("change", on_change_2)
def on_click_11():
    $("models").value = ""
    load("")
$("newm").addEventListener("click", on_click_11)
$("export").addEventListener("click", exportModel)
def on_click_12():
    return $("impIn").click()
$("import").addEventListener("click", on_click_12)
def on_change_3(e):
    if e.target.files[0]:
        importModel(e.target.files[0])
    e.target.value = ""
$("impIn").addEventListener("change", on_change_3)
async def on_click_13():
    if current and current.id and confirm("Delete \"" + current.name + "\"?"):
        await rem(current.id)
        current = None
        await refreshList()
        $("models").value = ""
        load("")
$("del").addEventListener("click", on_click_13)
stats()
sizeUi()
ui()
drawChart()
refreshList()
