# radix: js wrap
# Radii Lab (Unlicense / CC0): create, train and use your own small AI in the browser. Training runs in lab-worker.js. Models live in IndexedDB.
use strict
$ = lambda id: document.getElementById(id)
SIZES = {"tiny": ["Tiny", "about 20k numbers, learns in seconds, best for short phrases"], "small": ["Small", "about 100k numbers, a good start (about a minute)"], "medium": ["Medium", "about 300k numbers, remembers more, slower to train"]}
size = "small"
current = None
worker = None
busy = False
corpus = ""
sents = []
mode = "write"
genId = 0
esc = lambda s: String(s).replace(regex(r'[&<>"]', "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
# ---------- storage ----------
def DB():
    def fn_ok_2(ok, no):
        r = indexedDB.open("radii-lab", 1)
        r.onupgradeneeded = lambda: r.result.createObjectStore("models", {"keyPath": "id"})
        r.onsuccess = lambda: ok(r.result)
        r.onerror = lambda: no(r.error)
    return new Promise(fn_ok_2)
async def tx(mode_, fn):
    db = await DB()
    def fn_ok_3(ok, no):
        t = db.transaction("models", mode_)
        s = t.objectStore("models")
        r = fn(s)
        t.oncomplete = lambda: ok(r and r.result)
        t.onerror = lambda: no(t.error)
    return new Promise(fn_ok_3)
all = lambda: tx("readonly", lambda s: s.getAll())
put = lambda m: tx("readwrite", lambda s: s.put(m))
rem = lambda id: tx("readwrite", lambda s: s.delete(id))
# ---------- text ----------
tokensOf = lambda t: String(t).toLowerCase().match(regex(r"[a-z0-9À-ɏ]+(?:['’\-][a-z0-9À-ɏ]+)*", "g")) or []
def sentencesOf(text):
    out = []
    def each_p(p):
        def each_s_2(s):
            s = s.trim().replace(regex(r"\s+", "g"), " ")
            if s.split(" ").length >= 4 and s.length < 400:
                out.push(s)
        return p.split(regex(r"(?<=[.!?])\s+", "")).forEach(each_s_2)
    String(text).replace(regex(r"\r", "g"), "").split(regex(r"\n+", "")).forEach(each_p)
    return out.slice(0, 4000)
def clean(t):
    return String(t).replace(regex(r"```[\s\S]*?```", "g"), " ").replace(regex(r"#[A-Z]{1,2}#([^#\n]*)#", "g"), "$1").replace(regex(r"^#{1,6}\s+", "gm"), "").replace(regex(r"[*_`>]", "g"), "").replace(regex(r"\[([^\]]+)\]\([^)]+\)", "g"), "$1")
def stats():
    t = tokensOf($("data").value)
    v = new Set(t)
    $("stats").innerHTML = "<span><b>" + t.length.toLocaleString() + "</b> words</span><span><b>" + v.size.toLocaleString() + "</b> different</span><span>" + ("add more text for a better AI" if t.length < 300 else ("a good start" if t.length < 3000 else "plenty to learn from")) + "</span>"
# ---------- the worker ----------
def startWorker():
    if worker:
        return worker
    worker = new Worker("lab-worker.js?v=20261219p")
    worker.onmessage = onMsg
    def fn_e(e):
        $("err").textContent = "The worker stopped: " + (e.message or "unknown")
        busy = False
        ui()
    worker.onerror = fn_e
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
        const mod = m.model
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
        const f = pending[m.id]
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
    qt = tokensOf(q).filter(lambda w: w.length > 2)
    if not qt.length:
        return []
    df = {}
    def map_s(s):
        st = new Set(tokensOf(s))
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
            if st.has(w) or [*st].some(lambda x: x.startsWith(w.slice(0, 5)) and w.length > 4):
                sc += Math.log(1 + n / (1 + (df[w] or 0)))
                hit += 1
        qt.forEach(each_w_2)
        return {"i": i, "sc": sc / Math.sqrt(Math.max(5, st.size)) * (0.6 + 0.4 * hit / qt.length), "hit": hit}
    return sets.map(map_st).filter(lambda r: r.hit).sort(lambda a, b: b.sc - a.sc)
def gen(prompt, n, temp):
    def fn_ok_4(ok):
        id = (++genId)
        pending[id] = ok
        startWorker().postMessage({"t": "gen", "id": id, "model": {"cfg": current.cfg, "vocab": current.vocab, "E": current.E, "W1": current.W1, "b1": current.b1, "W2": current.W2, "b2": current.b2, "loss": current.loss}, "prompt": prompt, "n": n, "temp": temp, "topk": 8})
    return new Promise(fn_ok_4)
async def go():
    if not current or not current.E:
        return
    p = $("prompt").value.trim()
    n = +$("len").value
    t = +$("temp").value
    $("go").disabled = True
    $("out").innerHTML = "<span class=\"muted\">Thinking...</span>"
    if mode == "ask":
        const r = idfRank(p)
        if r.length and r[0].hit >= 1:
            const top = r.slice(0, 2).map(lambda x: esc(current.sents[x.i]))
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
    ms.sort(lambda a, b: b.updated - a.updated)
    $("models").innerHTML = "<option value=\"\">New model</option>" + ms.map(lambda m: "<option value=\"" + m.id + "\">" + esc(m.name) + "</option>").join("")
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
    m = ms.find(lambda x: x.id == id)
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
    document.querySelectorAll("#size button").forEach(lambda b: b.classList.toggle("on", b.dataset.v == size))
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
    u = new Uint8Array(buf.buffer or buf)
    s = ""
    cfor let i = 0; i < u.length; i += 8192:
        s += String.fromCharCode.apply(0, u.subarray(i, i + 8192))
    return btoa(s)
def unb64(s):
    b = atob(s)
    u = new Uint8Array(b.length)
    cfor let i = 0; i < b.length; i += 1:
        u[i] = b.charCodeAt(i)
    return new Float32Array(u.buffer)
def exportModel():
    m = current
    o = {"format": "radii-lab", "v": 1, "name": m.name, "cfg": m.cfg, "vocab": m.vocab, "loss": m.loss, "sents": m.sents or [], "E": b64(m.E), "W1": b64(m.W1), "b1": b64(m.b1), "W2": b64(m.W2), "b2": b64(m.b2)}
    a = document.createElement("a")
    a.href = URL.createObjectURL(new Blob([JSON.stringify(o)], {"type": "application/json"}))
    a.download = (m.name or "ai").replace(regex(r"[^\w -]+", "g"), "") + ".rlab.json"
    document.body.appendChild(a)
    a.click()
    a.remove()
def importModel(file):
    fr = new FileReader()
    def fn_2():
        try:
            const o = JSON.parse(fr.result)
            if o.format != "radii-lab":
                raise new Error("not a model")
            current = {"id": "m" + Date.now().toString(36), "created": Date.now(), "updated": Date.now(), "name": o.name or "Imported AI", "cfg": o.cfg, "vocab": o.vocab, "loss": o.loss or [], "sents": o.sents or [], "E": unb64(o.E), "W1": unb64(o.W1), "b1": unb64(o.b1), "W2": unb64(o.W2), "b2": unb64(o.b2)}
            def then_3():
                $("models").value = current.id
                $("name").value = current.name
                ui()
                drawChart()
            put(current).then(refreshList).then(then_3)
        except Exception as e:
            $("err").textContent = "That file is not a Lab model."
    fr.onload = fn_2
    fr.readAsText(file)
# wiring
$("data").addEventListener("input", stats)
def each_b(b):
    def on_click_2():
        size = b.dataset.v
        sizeUi()
    return b.addEventListener("click", on_click_2)
document.querySelectorAll("#size button").forEach(each_b)
def on_input(e):
    $("epv").textContent = e.target.value
$("epochs").addEventListener("input", on_input)
def on_input_2(e):
    $("tv").textContent = e.target.value
$("temp").addEventListener("input", on_input_2)
def on_input_3(e):
    $("lv").textContent = e.target.value
$("len").addEventListener("input", on_input_3)
$("train").addEventListener("click", lambda: train(False))
$("more").addEventListener("click", lambda: train(True))
$("stop").addEventListener("click", lambda: worker and worker.postMessage({"t": "stop"}))
def on_click_3():
    $("data").value = ""
    stats()
$("clear").addEventListener("click", on_click_3)
$("files").addEventListener("click", lambda: $("fileIn").click())
async def on_change(e):
    t = ""
    for f in e.target.files:
        t += "\n\n" + await f.text()
    $("data").value = ($("data").value + t).trim()
    stats()
    e.target.value = ""
$("fileIn").addEventListener("change", on_change)
def on_click_4():
    try:
        const ws = JSON.parse(localStorage.getItem("flowbin_workspace_v1") or "null")
        const ps = Object.values(ws.pages).filter(lambda p: p.type == "page" and not p.trashed and p.body) if ws and ws.pages else []
        if not ps.length:
            $("err").textContent = "No Flowbin pages were found on this address."
            return
        $("data").value = ($("data").value + "\n\n" + ps.map(lambda p: p.title + ".\n" + clean(p.body)).join("\n\n")).trim()
        stats()
    except Exception as e:
        $("err").textContent = "Could not read your pages."
$("pages").addEventListener("click", on_click_4)
async def on_click_5():
    try:
        const j = await (await fetch("libfacts.json?v=20261214b")).json()
        $("data").value = ($("data").value + "\n\n" + j.items.map(lambda x: x.a).join("\n")).trim()
        stats()
    except Exception as e:
        $("err").textContent = "Could not load the fact shelf."
$("shelf").addEventListener("click", on_click_5)
def on_click_6(e):
    b = e.target.closest("button")
    if not b:
        return
    mode = b.dataset.t
    document.querySelectorAll("#tabs button").forEach(lambda x: x.classList.toggle("on", x == b))
    $("prompt").placeholder = "What is a bear?" if mode == "ask" else "Once upon a time"
    ui()
$("tabs").addEventListener("click", on_click_6)
$("go").addEventListener("click", go)
def on_keydown(e):
    if e.key == "Enter" and not $("go").disabled:
        go()
$("prompt").addEventListener("keydown", on_keydown)
def on_click_7():
    navigator.clipboard and navigator.clipboard.writeText($("out").textContent)
$("copy").addEventListener("click", on_click_7)
$("models").addEventListener("change", lambda e: load(e.target.value))
def on_click_8():
    $("models").value = ""
    load("")
$("newm").addEventListener("click", on_click_8)
$("export").addEventListener("click", exportModel)
$("import").addEventListener("click", lambda: $("impIn").click())
def on_change_2(e):
    if e.target.files[0]:
        importModel(e.target.files[0])
    e.target.value = ""
$("impIn").addEventListener("change", on_change_2)
async def on_click_9():
    if current and current.id and confirm("Delete \"" + current.name + "\"?"):
        await rem(current.id)
        current = None
        await refreshList()
        $("models").value = ""
        load("")
$("del").addEventListener("click", on_click_9)
stats()
sizeUi()
ui()
drawChart()
refreshList()
