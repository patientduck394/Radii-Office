# radix: js wrap
# Audy: the studio (piano roll, tracks, sounds, mixer, keyboard, save and export). Sounds come from engine.js, which asks Suave.
js("'use strict'")
A = window.AudyEngine
$ = lambda s, r: (r or document).querySelector(s)
$$ = lambda s, r: [*(r or document).querySelectorAll(s)]
ICONS = {"undo": "M9 14L4 9l5-5M4 9h10a6 6 0 010 12h-3", "redo": "M15 14l5-5-5-5M20 9H10a6 6 0 000 12h3", "plus": "M12 5v14M5 12h14", "open": "M3 7a2 2 0 012-2h4l2 2h8a2 2 0 012 2v8a2 2 0 01-2 2H5a2 2 0 01-2-2z", "save": "M5 3h11l4 4v13a1 1 0 01-1 1H5a1 1 0 01-1-1V4a1 1 0 011-1zM8 3v6h8M8 21v-7h8v7", "export": "M12 3v12M7 8l5-5 5 5M5 21h14", "spark": "M12 3l2 6 6 2-6 2-2 6-2-6-6-2 6-2z", "pencil": "M4 20l4-1L19 8l-3-3L5 16zM14 7l3 3", "select": "M4 4h4M10 4h4M16 4h4v4M20 10v4M20 16v4h-4M14 20h-4M8 20H4v-4M4 14v-4M4 8V4", "eraser": "M7 20h13M5 15l8-8 6 6-5 5H8zM9 11l6 6", "lock": "M6 11h12v9H6zM8 11V8a4 4 0 018 0v3", "zoomin": "M11 4a7 7 0 100 14 7 7 0 000-14zM21 21l-5-5M8 11h6M11 8v6", "zoomout": "M11 4a7 7 0 100 14 7 7 0 000-14zM21 21l-5-5M8 11h6", "start": "M6 5v14M18 5L9 12l9 7z", "play": "M7 4l13 8-13 8z", "stop": "M6 6h12v12H6z", "rec": "M12 7a5 5 0 100 10 5 5 0 000-10z", "loop": "M17 2l4 4-4 4M3 11V9a3 3 0 013-3h15M7 22l-4-4 4-4M21 13v2a3 3 0 01-3 3H3", "metro": "M8 21h8l-2-17h-4zM12 14l5-7", "trash": "M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13", "copy": "M9 9h11v11H9zM5 15V4h11", "mic": "M12 3a3 3 0 013 3v5a3 3 0 01-6 0V6a3 3 0 013-3zM6 11a6 6 0 0012 0M12 17v4", "file": "M6 3h9l4 4v14H6zM14 3v5h5"}
@arrow
def _cbs15d_1(e):
    p = ICONS[e.dataset.i]
    if p:
        e.innerHTML = ("<svg viewBox=\"0 0 24 24\"><path d=\"" + p) + "\"/></svg>"
$$("[data-i]").forEach(_cbs15d_1)
svg = lambda n: ("<svg viewBox=\"0 0 24 24\"><path d=\"" + ICONS[n]) + "\"/></svg>"
@arrow
def _cbs15d_2(m):
    t = $("#toast")
    t.textContent = m
    t.classList.add("on")
    clearTimeout(toast.t)
    toast.t = setTimeout(lambda: t.classList.remove("on"), 2400)
toast = _cbs15d_2
uid = lambda: Math.random().toString(36).slice(2, 9)
COLORS = ["#06b6d4", "#f97316", "#38bdf8", "#fb923c", "#0891b2", "#fdba74", "#22d3ee", "#ea580c"]
SCALES = {"Chromatic (off)": None, "Major": [0, 2, 4, 5, 7, 9, 11], "Minor": [0, 2, 3, 5, 7, 8, 10], "Dorian": [0, 2, 3, 5, 7, 9, 10], "Phrygian": [0, 1, 3, 5, 7, 8, 10], "Lydian": [0, 2, 4, 6, 7, 9, 11], "Mixolydian": [0, 2, 4, 5, 7, 9, 10], "Harmonic minor": [0, 2, 3, 5, 7, 8, 11], "Major pentatonic": [0, 2, 4, 7, 9], "Minor pentatonic": [0, 3, 5, 7, 10], "Blues": [0, 3, 5, 6, 7, 10]}
BLACK = [1, 3, 6, 8, 10]
# ---------- the song ----------
@arrow
def _cbs15d_3(inst, n):
    c = A.byId[inst] or A.byId.sine
    return {"id": uid(), "name": c.name + ((" " + n) if (n > 1) else ""), "inst": inst, "color": COLORS[(n + 7) % COLORS.length], "vol": 0.8, "pan": 0, "mute": False, "solo": False, "fx": {}, "notes": [], "root": 60}
newTrack = _cbs15d_3
proj = {"name": "Untitled song", "bpm": 110, "bars": 8, "tracks": []}
sel = None
# the selected track id
S = {"tool": "draw", "grid": 0.25, "key": 0, "scale": None, "lock": False, "chord": 0, "vel": 0.8, "lastLen": 0.5, "ppb": 56, "loop": True, "metro": False, "rec": False, "notes": new Set(), "rtab": "sound", "ltab": "tracks", "kbOct": 4}
undoStack = []
redoStack = []
lastSnap = ""
snap = lambda: JSON.stringify(proj)
def commit():
    s = snap()
    if s == lastSnap:
        return
    undoStack.push(lastSnap)
    if undoStack.length > 120:
        undoStack.shift()
    redoStack = []
    lastSnap = s
    changed()
def restore(s):
    proj = JSON.parse(s)
    lastSnap = s
    S.notes.clear()
    if not track():
        sel = proj.tracks[0].id if proj.tracks[0] else None
    $("#title").value = proj.name
    $("#bpm").value = proj.bpm
    $("#bars").value = proj.bars
    changed(True)
@arrow
def _cbs15d_4():
    if not undoStack.length:
        return
    redoStack.push(lastSnap)
    restore(undoStack.pop())
undo = _cbs15d_4
@arrow
def _cbs15d_5():
    if not redoStack.length:
        return
    undoStack.push(lastSnap)
    restore(redoStack.pop())
redo = _cbs15d_5
track = lambda id: proj.tracks.find(lambda t: t.id == (id or sel))
len = lambda: proj.bars * 4
saveT = 0
def changed(rebuild):
    A.updateTracks(proj.tracks)
    drawLeft()
    drawRight()
    dirty = True
    clearTimeout(saveT)
    saveT = setTimeout(autosave, 700)
    $("#roll").classList.toggle("none", not proj.tracks.length)
# ---------- storage ----------
@arrow
def _cbs15d_8(mode, fn):
    @arrow
    def _cbs15d_9(ok, no):
        r = indexedDB.open("audy", 1)
        r.onupgradeneeded = lambda: r.result.createObjectStore("kv")
        r.onerror = lambda: no(r.error)
        @arrow
        def _cbs15d_10():
            q = fn(r.result.transaction("kv", mode).objectStore("kv"))
            q.onsuccess = lambda: ok(q.result)
            q.onerror = lambda: no(q.error)
        r.onsuccess = _cbs15d_10
    return new Promise(_cbs15d_9)
idb = _cbs15d_8
@arrow
def _cbs15d_11():
    o = {}
    for t in proj.tracks:
        if (t.asset and A.assets[t.asset]) and (not o[t.asset]):
            o[t.asset] = {"name": t.assetName or "sample", "wav": A.bufferToB64Wav(A.assets[t.asset])}
    return o
assetsOut = _cbs15d_11
fileOut = lambda: JSON.stringify({"format": "audy", "v": 1, "proj": proj, "assets": assetsOut()})
async def load(txt):
    d = JSON.parse(txt)
    if d.format != "audy":
        raise new Error("This is not an Audy song")
    A.assets = {}
    forin id in d.assets or {}:
        try:
            A.assets[id] = await A.b64ToBuffer(d.assets[id].wav)
        except Exception as e:
            # skip
            pass
    A.stop(True)
    for t in proj.tracks:
        A.dropTrack(t)
    A.clearCache()
    proj = d.proj
    sel = proj.tracks[0].id if proj.tracks[0] else None
    undoStack = []
    redoStack = []
    lastSnap = snap()
    S.notes.clear()
    $("#title").value = proj.name
    $("#bpm").value = proj.bpm
    $("#bars").value = proj.bars
    changed(True)
    focusTrack()
@arrow
def _cbs15d_12():
    try:
        @arrow
        def _cbs15d_13():
            pass
        idb("readwrite", lambda s: s.put(fileOut(), "song")).catch(_cbs15d_13)
    except Exception as e:
        # private mode
        pass
autosave = _cbs15d_12
@arrow
def _cbs15d_14(name, data, type):
    a = document.createElement("a")
    a.href = URL.createObjectURL(new Blob([data], {"type": type}))
    a.download = name
    document.body.appendChild(a)
    a.click()
    @arrow
    def _cbs15d_15():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(_cbs15d_15, 500)
download = _cbs15d_14
fname = lambda: (proj.name or "song").replace(regex("[^\\w\\- ]+", "g"), "").trim() or "song"
# ---------- demo ----------
def demo():
    p = {"name": "Poolside Sunrise", "bpm": 100, "bars": 8, "tracks": []}
    @arrow
    def _cbs15d_16(inst, o):
        t = newTrack(inst, 1)
        Object.assign(t, o or {})
        p.tracks.push(t)
        return t
    add = _cbs15d_16
    N = lambda t, s, l, pit, v: t.notes.push({"s": s, "l": l, "p": pit, "v": 0.8 if (v == None) else v})
    chords = [[57, 60, 64], [53, 57, 60], [55, 60, 64], [55, 59, 62]]
    roots = [45, 41, 48, 43]
    drums = add("drumkit", {"name": "Drums", "color": "#f97316", "vol": 0.85})
    cfor let b = 0; b < 8; b += 1:
        const o = b * 4
        N(drums, o, 0.25, 0, 1)
        N(drums, o + 1.5, 0.25, 0, 0.8)
        N(drums, o + 2.5, 0.25, 0, 0.9)
        N(drums, o + 1, 0.25, 1, 0.9)
        N(drums, o + 3, 0.25, 1, 0.9)
        cfor let h = 0; h < 8; h += 1:
            N(drums, o + (h * 0.5), 0.25, 2, 0.45 if (h % 2) else 0.7)
        if (b % 4) == 0:
            N(drums, o, 0.5, 5, 0.6)
        if (b % 2) == 1:
            N(drums, o + 3.5, 0.25, 3, 0.7)
    bass = add("bass", {"name": "Bass", "color": "#0891b2", "vol": 0.8})
    cfor let b = 0; b < 8; b += 1:
        const r = roots[b % 4]
        const o = b * 4
        N(bass, o, 1.25, r, 0.9)
        N(bass, o + 1.5, 0.5, r, 0.7)
        N(bass, o + 2, 1, r + 7, 0.8)
        N(bass, o + 3, 0.75, r + 12, 0.7)
    pad = add("pad", {"name": "Pad", "color": "#38bdf8", "vol": 0.55, "fx": {"reverb": 0.4}})
    cfor let b = 0; b < 8; b += 1:
        for x in chords[b % 4]:
            N(pad, b * 4, 4, x + 12, 0.6)
    keys = add("electric_piano", {"name": "Keys", "color": "#fb923c", "vol": 0.65, "fx": {"reverb": 0.2}})
    cfor let b = 2; b < 8; b += 1:
        const c = chords[b % 4]
        cfor let i = 0; i < 8; i += 1:
            N(keys, (b * 4) + (i * 0.5), 0.45, (c[i % 3] + 12) + (12 if (i > 5) else 0), 0.8 if ((i % 4) == 0) else 0.55)
    lead = add("lead", {"name": "Lead", "color": "#f97316", "vol": 0.5, "fx": {"reverb": 0.25}})
    mel = [[76, 74, 72, 69], [72, 69, 67, 69], [76, 79, 76, 72], [74, 71, 67, 71]]
    cfor let b = 4; b < 8; b += 1:
        const m = mel[b % 4]
        N(lead, b * 4, 1, m[0])
        N(lead, (b * 4) + 1, 0.75, m[1])
        N(lead, (b * 4) + 2, 1, m[2])
        N(lead, (b * 4) + 3, 0.75, m[3])
    bell = add("bell", {"name": "Bells", "color": "#22d3ee", "vol": 0.4, "fx": {"reverb": 0.5}})
    cfor let b = 0; b < 8; b += 1:
        N(bell, (b * 4) + 2, 2, [81, 79, 84, 83][b % 4], 0.6)
    return p
def adopt(p):
    A.stop(True)
    for t in proj.tracks:
        A.dropTrack(t)
    A.clearCache()
    proj = p
    sel = proj.tracks[0].id if proj.tracks[0] else None
    undoStack = []
    redoStack = []
    lastSnap = snap()
    S.notes.clear()
    $("#title").value = proj.name
    $("#bpm").value = proj.bpm
    $("#bars").value = proj.bars
    changed(True)
    focusTrack()
# ---------- music helpers ----------
inScale = lambda p: (not S.scale) or S.scale.includes((((p - S.key) % 12) + 12) % 12)
@arrow
def _cbs15d_17(p):
    if (not S.lock) or (not S.scale):
        return p
    cfor let d = 0; d < 7; d += 1:
        if inScale(p + d):
            return p + d
        if inScale(p - d):
            return p - d
    return p
toScale = _cbs15d_17
def chordPitches(p):
    if S.chord == 0:
        return [p]
    if S.chord == 3:
        return [p, p + 7]
    degs = [0, 2, 4, 6] if (S.chord == 2) else [0, 2, 4]
    if not S.scale:
        return degs.map(lambda d, i: p + [0, 4, 7, 11][i])
    n = S.scale.length
    rel = (((p - S.key) % 12) + 12) % 12
    idx = S.scale.indexOf(rel)
    if idx < 0:
        return degs.map(lambda d, i: p + [0, 4, 7, 11][i])
    @arrow
    def _cbs15d_18(d):
        j = idx + d
        oct = Math.floor(j / n)
        return ((p - rel) + (oct * 12)) + S.scale[j % n]
    return degs.map(_cbs15d_18)
isDrum = lambda t: t and (t.inst == "drumkit")
# ---------- the roll ----------
cv = $("#cv")
g = cv.getContext("2d")
scroller = $("#scroller")
sizer = $("#sizer")
KW = 64
RH = 26
LO = 24
HI = 108
dirty = True
W = 0
H = 0
dpr = 1
rowH = lambda: 44 if isDrum(track()) else 17
nRows = lambda: 6 if isDrum(track()) else ((HI - LO) + 1)
rowOf = lambda p: p if isDrum(track()) else (HI - p)
pitchOf = lambda r: r if isDrum(track()) else (HI - r)
bx = lambda b: (KW + (b * S.ppb)) - scroller.scrollLeft
by = lambda r: (RH + (r * rowH())) - scroller.scrollTop
beatAt = lambda x: ((x + scroller.scrollLeft) - KW) / S.ppb
rowAt = lambda y: Math.floor(((y + scroller.scrollTop) - RH) / rowH())
@arrow
def _cbs15d_19(b, floor):
    q = S.grid
    return (Math.floor((b / q) + 1e-6) if floor else Math.round(b / q)) * q
snapB = _cbs15d_19
def sizeRoll():
    dpr = Math.min(2, window.devicePixelRatio or 1)
    W = scroller.clientWidth
    H = scroller.clientHeight
    cv.width = W * dpr
    cv.height = H * dpr
    cv.style.width = W + "px"
    cv.style.height = H + "px"
    sizer.style.width = ((KW + (len() * S.ppb)) + 240) + "px"
    sizer.style.height = ((RH + (nRows() * rowH())) + 12) + "px"
    dirty = True
new ResizeObserver(sizeRoll).observe(scroller)
@arrow
def _cbs15d_20():
    dirty = True
scroller.addEventListener("scroll", _cbs15d_20)
def focusTrack():
    t = track()
    sizeRoll()
    if not t:
        return
    let m = A.byId[t.inst].home if A.byId[t.inst] else 60
    if t.notes.length:
        const ps = t.notes.map(lambda n: n.p).sort(lambda a, b: a - b)
        m = ps[ps.length >> 1]
    scroller.scrollTop = 0 if isDrum(t) else Math.max(0, (RH + (rowOf(m) * rowH())) - (H / 2))
    dirty = True
def draw():
    t = track()
    g.setTransform(dpr, 0, 0, dpr, 0, 0)
    g.fillStyle = "#f3f9fc"
    g.fillRect(0, 0, W, H)
    if not t:
        return
    rh = rowH()
    n = nRows()
    r0 = Math.max(0, rowAt(RH))
    r1 = Math.min(n - 1, rowAt(H))
    const drum = isDrum(t)
    x0 = KW
    endX = bx(len())
    g.save()
    g.beginPath()
    g.rect(KW, RH, W - KW, H - RH)
    g.clip()
    cfor let r = r0; r <= r1; r += 1:
        const p = pitchOf(r)
        const y = by(r)
        let fill = ("#f7fbfd" if (r % 2) else "#ffffff") if drum else ("#eef5f9" if BLACK.includes(((p % 12) + 12) % 12) else "#ffffff")
        if (not drum) and S.scale:
            const rel = (((p - S.key) % 12) + 12) % 12
            if rel == 0:
                fill = "#ffeedd"
            elif S.scale.includes(rel):
                fill = "#e4f9fd"
        g.fillStyle = fill
        g.fillRect(x0, y, W - x0, rh)
        g.fillStyle = "rgba(148,163,184,.25)"
        g.fillRect(x0, (y + rh) - 1, W - x0, 1)
        if (not drum) and ((p % 12) == 0):
            g.fillStyle = "rgba(6,182,212,.35)"
            g.fillRect(x0, (y + rh) - 1, W - x0, 1)
    b0 = Math.max(0, Math.floor(beatAt(KW)))
    b1 = Math.min(len(), Math.ceil(beatAt(W)))
    gs = S.grid if (S.grid >= 0.25) else 0.25
    # grid lines
    cfor let b = Math.floor(b0 / gs) * gs; b <= (b1 + 1e-6); b += gs:
        const x = Math.round(bx(b)) + 0.5
        const bar = Math.abs(b % 4) < 1e-6
        const beat = Math.abs(b % 1) < 1e-6
        g.fillStyle = "rgba(15,23,42,.28)" if bar else ("rgba(100,116,139,.32)" if beat else "rgba(148,163,184,.16)")
        g.fillRect(x, RH, 1, H - RH)
    if endX < W:
        g.fillStyle = "rgba(226,232,240,.7)"
        g.fillRect(Math.max(KW, endX), RH, W, H - RH)
    # the other tracks, ghosted
    g.globalAlpha = 0.14
    for o in proj.tracks:
        if (o != t) and ((not isDrum(o)) == (not drum)):
            g.fillStyle = o.color
            for nt in o.notes:
                const r = rowOf(nt.p)
                if (r < r0) or (r > r1):
                    continue
                g.fillRect(bx(nt.s), by(r) + 3, Math.max(3, nt.l * S.ppb), rh - 6)
    g.globalAlpha = 1
    # notes
    for nt in t.notes:
        const r = rowOf(nt.p)
        if (r < r0) or (r > r1):
            continue
        const x = bx(nt.s)
        const w = Math.max(4, (nt.l * S.ppb) - 1)
        if (x > W) or ((x + w) < KW):
            continue
        const y = by(r) + 1
        const h = rh - 2
        const on = S.notes.has(nt)
        g.globalAlpha = 0.45 + (0.55 * (0.8 if (nt.v == None) else nt.v))
        g.fillStyle = t.color
        rr(x, y, w, h, Math.min(6, h / 2))
        g.fill()
        g.globalAlpha = 1
        g.fillStyle = "rgba(255,255,255,.35)"
        rr(x + 1, y + 1, Math.max(0, w - 2), Math.min(5, h / 3), 3)
        g.fill()
        if on:
            g.lineWidth = 2
            g.strokeStyle = "#0f172a"
            rr(x, y, w, h, Math.min(6, h / 2))
            g.stroke()
            g.lineWidth = 1
            g.strokeStyle = "#fff"
            rr(x + 1.5, y + 1.5, w - 3, h - 3, Math.min(5, h / 2))
            g.stroke()
        if ((w > 30) and (h > 12)) and (not drum):
            g.fillStyle = "rgba(255,255,255,.92)"
            g.font = "700 10px Inter, sans-serif"
            g.fillText(A.noteName(nt.p), x + 5, (y + h) - 4)
    if box:
        g.fillStyle = "rgba(6,182,212,.14)"
        g.strokeStyle = "#06b6d4"
        g.lineWidth = 1.5
        const x = Math.min(box.x0, box.x1)
        const y = Math.min(box.y0, box.y1)
        g.fillRect(x, y, Math.abs(box.x1 - box.x0), Math.abs(box.y1 - box.y0))
        g.strokeRect(x, y, Math.abs(box.x1 - box.x0), Math.abs(box.y1 - box.y0))
    g.restore()
    # keys
    g.save()
    g.beginPath()
    g.rect(0, RH, KW, H - RH)
    g.clip()
    cfor let r = r0; r <= r1; r += 1:
        const p = pitchOf(r)
        const y = by(r)
        if drum:
            g.fillStyle = "#fff1e3" if (r % 2) else "#e8fcfe"
            g.fillRect(0, y, KW, rh)
            g.fillStyle = "#0c4a6e"
            g.font = "700 12px Inter, sans-serif"
            g.fillText(A.DRUMS[p].label, 10, (y + (rh / 2)) + 4)
        else:
            const bk = BLACK.includes(((p % 12) + 12) % 12)
            g.fillStyle = "#fdba74" if heldKeys.has(p) else ("#1e293b" if bk else "#fff")
            g.fillRect(0, y, KW, rh)
            g.fillStyle = "rgba(148,163,184,.5)"
            g.fillRect(0, (y + rh) - 1, KW, 1)
            if (p % 12) == 0:
                g.fillStyle = "#7c2d12" if heldKeys.has(p) else "#0891b2"
                g.font = "800 10px Inter, sans-serif"
                g.fillText(A.noteName(p), KW - 28, (y + rh) - 4)
    g.fillStyle = "rgba(148,163,184,.5)"
    g.fillRect(KW - 1, RH, 1, H)
    g.restore()
    # ruler
    g.fillStyle = "#f1f9fc"
    g.fillRect(0, 0, W, RH)
    g.fillStyle = "rgba(148,163,184,.5)"
    g.fillRect(0, RH - 1, W, 1)
    g.save()
    g.beginPath()
    g.rect(KW, 0, W - KW, RH)
    g.clip()
    g.font = "700 11px Inter, sans-serif"
    g.fillStyle = "#475569"
    cfor let b = Math.floor(b0); b <= b1; b += 1:
        const x = Math.round(bx(b)) + 0.5
        const bar = (b % 4) == 0
        g.fillStyle = "#475569" if bar else "rgba(148,163,184,.7)"
        g.fillRect(x, 4 if bar else (RH - 9), 1, (RH - 4) if bar else 8)
        if bar:
            g.fillStyle = "#0f172a"
            g.fillText(String((b / 4) + 1), x + 5, 16)
    g.restore()
    g.fillStyle = "#f1f9fc"
    g.fillRect(0, 0, KW, RH)
    g.fillStyle = "#0891b2"
    g.font = "800 11px Space Grotesk, Inter, sans-serif"
    g.fillText("DRUMS" if drum else (((A.NOTE_NAMES[S.key] + " ") + $("#scale").value.split(" ")[0]) if S.scale else "NOTES"), 8, 17)
    # the playhead
    ph = A.beat() if A.state.playing else A.state.from
    px = bx(ph)
    if (px >= (KW - 1)) and (px <= W):
        g.fillStyle = "#f97316"
        g.fillRect(Math.round(px), 0, 2, H)
        g.beginPath()
        g.moveTo(px - 6, 0)
        g.lineTo(px + 7, 0)
        g.lineTo(px + 1, 10)
        g.closePath()
        g.fill()
def rr(x, y, w, h, r):
    g.beginPath()
    g.moveTo(x + r, y)
    g.arcTo(x + w, y, x + w, y + h, r)
    g.arcTo(x + w, y + h, x, y + h, r)
    g.arcTo(x, y + h, x, y, r)
    g.arcTo(x, y, x + w, y, r)
    g.closePath()
# mouse on the roll
drag = None
box = None
heldKeys = new Set()
@arrow
def _cbs15d_21(x, y):
    t = track()
    if not t:
        return None
    r = rowAt(y)
    p = pitchOf(r)
    b = beatAt(x)
    cfor let i = t.notes.length - 1; i >= 0; i -= 1:
        const n = t.notes[i]
        if ((n.p == p) and (b >= n.s)) and (b <= (n.s + Math.max(n.l, 4 / S.ppb))):
            return n
    return None
noteAt = _cbs15d_21
def audition(p, ms):
    t = track()
    if not t:
        return
    stop = A.fire(t, p, 0.9, 0.7)
    if stop:
        setTimeout(lambda: stop(), ms or 260)
cv.addEventListener("contextmenu", lambda e: e.preventDefault())
@arrow
def _cbs15d_22(e):
    t = track()
    if not t:
        return
    cv.setPointerCapture(e.pointerId)
    rc = cv.getBoundingClientRect()
    x = e.clientX - rc.left
    y = e.clientY - rc.top
    A.ctx()
    if (y < RH) and (x >= KW):
        drag = {"kind": "seek"}
        seek(snapB(Math.max(0, Math.min(len(), beatAt(x)))))
        return
    if (x < KW) and (y >= RH):
        const p = pitchOf(rowAt(y))
        heldKeys.add(p)
        const stop = A.fire(t, p, 1.5, 0.8)
        drag = {"kind": "key", "p": p, "stop": stop}
        dirty = True
        return
    if y < RH:
        return
    nt = noteAt(x, y)
    if (e.button == 2) or (S.tool == "erase"):
        drag = {"kind": "erase"}
        if nt:
            t.notes.splice(t.notes.indexOf(nt), 1)
            S.notes.delete(nt)
            drag.did = True
        dirty = True
        return
    if nt:
        if not S.notes.has(nt):
            if not e.shiftKey:
                S.notes.clear()
            S.notes.add(nt)
        elif e.shiftKey:
            S.notes.delete(nt)
            dirty = True
            return
        const edge = (x > (bx(nt.s + nt.l) - 7)) and ((nt.l * S.ppb) > 14)
        const orig = new Map([*S.notes].map(lambda n: [n, {"s": n.s, "l": n.l, "p": n.p}]))
        drag = {"kind": "resize" if edge else "move", "b0": beatAt(x), "r0": rowAt(y), "orig": orig, "main": nt, "moved": False}
        if not edge:
            audition(nt.p)
        dirty = True
        return
    if S.tool == "select":
        if not e.shiftKey:
            S.notes.clear()
        drag = {"kind": "box"}
        box = {"x0": x, "y0": y, "x1": x, "y1": y}
        dirty = True
        return
    # draw: a new note (or chord)
    S.notes.clear()
    s = Math.max(0, snapB(beatAt(x), True))
    let p = pitchOf(rowAt(y))
    if not drum():
        p = Math.max(LO, Math.min(HI, toScale(p)))
    if s >= len():
        return
    made = ([p] if drum() else chordPitches(p)).map(lambda q: {"s": s, "l": S.lastLen, "p": q, "v": S.vel})
    @arrow
    def _cbs15d_23(n):
        t.notes.push(n)
        S.notes.add(n)
    made.forEach(_cbs15d_23)
    audition(p)
    drag = {"kind": "resize", "b0": s + S.lastLen, "r0": rowAt(y), "orig": new Map(made.map(lambda n: [n, {"s": n.s, "l": n.l, "p": n.p}])), "main": made[0], "moved": False, "fresh": True}
    dirty = True
cv.addEventListener("pointerdown", _cbs15d_22)
drum = lambda: isDrum(track())
@arrow
def _cbs15d_24(e):
    rc = cv.getBoundingClientRect()
    x = e.clientX - rc.left
    y = e.clientY - rc.top
    t = track()
    if not drag:
        const nt = noteAt(x, y) if ((t and (y > RH)) and (x > KW)) else None
        cv.style.cursor = "default" if (not t) else ("pointer" if (x < KW) else ("col-resize" if (y < RH) else ("ew-resize" if (((nt and (x > (bx(nt.s + nt.l) - 7))) and ((nt.l * S.ppb) > 14)) and (S.tool != "erase")) else (("not-allowed" if (S.tool == "erase") else "grab") if nt else ("crosshair" if (S.tool == "select") else ("default" if (S.tool == "erase") else "cell"))))))
        return
    if drag.kind == "seek":
        seek(snapB(Math.max(0, Math.min(len(), beatAt(x)))))
        return
    if drag.kind == "key":
        const p = pitchOf(rowAt(y))
        if (p != drag.p) and (y > RH):
            heldKeys.delete(drag.p)
            drag.stop and drag.stop()
            drag.p = p
            heldKeys.add(p)
            drag.stop = A.fire(t, p, 1.5, 0.8)
            dirty = True
        return
    if drag.kind == "erase":
        const nt = noteAt(x, y)
        if nt:
            t.notes.splice(t.notes.indexOf(nt), 1)
            S.notes.delete(nt)
            drag.did = True
            dirty = True
        return
    if drag.kind == "box":
        box.x1 = x
        box.y1 = y
        const xa = Math.min(box.x0, box.x1)
        const xb = Math.max(box.x0, box.x1)
        const ya = Math.min(box.y0, box.y1)
        const yb = Math.max(box.y0, box.y1)
        for n in t.notes:
            const nx = bx(n.s)
            const ny = by(rowOf(n.p))
            const hit = (((nx < xb) and ((nx + (n.l * S.ppb)) > xa)) and (ny < yb)) and ((ny + rowH()) > ya)
            if hit:
                S.notes.add(n)
            elif not e.shiftKey:
                S.notes.delete(n)
        dirty = True
        return
    db = snapB((beatAt(x) - drag.b0) + 0, False)
    dr = rowAt(y) - drag.r0
    drag.moved = True
    if drag.kind == "move":
        const dp = (-dr) * ((-1) if drum() else 1)
        let minS = Infinity
        for n, o in drag.orig:
            minS = Math.min(minS, o.s)
        const dbs = Math.max(db, -minS)
        for n, o in drag.orig:
            n.s = o.s + dbs
            const np = Math.max(0 if drum() else LO, Math.min(5 if drum() else HI, o.p + dp))
            n.p = np if drum() else toScale(np)
        if drag.main.p != drag.lastP:
            drag.lastP = drag.main.p
            audition(drag.main.p, 160)
    else:
        for n, o in drag.orig:
            n.l = Math.max(S.grid, snapB(o.l + ((beatAt(x) - drag.b0) if drag.fresh else (beatAt(x) - drag.b0))))
    dirty = True
cv.addEventListener("pointermove", _cbs15d_24)
@arrow
def _cbs15d_25():
    if not drag:
        return
    d = drag
    drag = None
    box = None
    if d.kind == "key":
        heldKeys.delete(d.p)
        d.stop and d.stop()
        dirty = True
        return
    if (d.kind == "resize") or (d.kind == "move"):
        if (d.kind == "resize") and d.main:
            S.lastLen = d.main.l
        const t = track()
        if t:
            for n in S.notes:
                n.l = Math.min(n.l, len() - n.s)
    if (d.kind != "seek") and (d.kind != "box"):
        commit()
    dirty = True
endDrag = _cbs15d_25
cv.addEventListener("pointerup", endDrag)
cv.addEventListener("pointercancel", endDrag)
@arrow
def _cbs15d_26(e):
    if e.ctrlKey or e.metaKey:
        e.preventDefault()
        zoom(1.12 if (e.deltaY < 0) else (1 / 1.12))
cv.addEventListener("wheel", _cbs15d_26, {"passive": False})
@arrow
def _cbs15d_27(f):
    S.ppb = Math.max(14, Math.min(220, S.ppb * f))
    sizeRoll()
zoom = _cbs15d_27
$("#zin").onclick = lambda: zoom(1.25)
$("#zout").onclick = lambda: zoom(0.8)
def seek(b):
    A.state.from = b
    if A.state.playing:
        A.start(proj, b, {"loop": S.loop, "metro": S.metro, "onStop": stopped})
    dirty = True
# ---------- transport ----------
@arrow
def _cbs15d_28():
    $("#play").innerHTML = svg("play")
    if window.VidaBg:
        VidaBg.mode("cyan")
    if S.rec:
        S.rec = False
        $("#rec").classList.remove("on")
stopped = _cbs15d_28
async def play():
    if A.state.playing:
        A.stop()
        return
    A.ctx()
    if not proj.tracks.length:
        toast("Add a sound first!")
        return
    from_ = A.state.from
    if from_ >= (len() - 0.01):
        from_ = 0
    A.start(proj, from_, {"loop": S.loop, "metro": S.metro, "onStop": stopped})
    $("#play").innerHTML = svg("stop")
    if window.VidaBg:
        VidaBg.mode("orange")
$("#play").innerHTML = svg("play")
$("#play").onclick = play
$("#tostart").onclick = lambda: seek(0)
@arrow
def _cbs15d_29():
    S.rec = not S.rec
    $("#rec").classList.toggle("on", S.rec)
    if S.rec:
        toast("Recording: play the keyboard on your computer or the one below!")
        if not A.state.playing:
            play()
$("#rec").onclick = _cbs15d_29
@arrow
def _cbs15d_30():
    S.loop = not S.loop
    $("#loop").classList.toggle("on", S.loop)
    if A.state.playing:
        A.start(proj, A.beat(), {"loop": S.loop, "metro": S.metro, "onStop": stopped})
$("#loop").onclick = _cbs15d_30
$("#loop").classList.add("on")
@arrow
def _cbs15d_31():
    S.metro = not S.metro
    $("#metro").classList.toggle("on", S.metro)
    if A.state.playing:
        A.state.metro = S.metro
$("#metro").onclick = _cbs15d_31
@arrow
def _cbs15d_32(e):
    v = Math.max(40, Math.min(240, (+e.target.value) or 110))
    e.target.value = v
    A.retime(proj.bpm, v)
    proj.bpm = v
    commit()
$("#bpm").onchange = _cbs15d_32
@arrow
def _cbs15d_33(e):
    v = Math.max(1, Math.min(64, Math.round((+e.target.value) or 8)))
    e.target.value = v
    proj.bars = v
    for t in proj.tracks:
        t.notes = t.notes.filter(lambda n: n.s < (v * 4))
    sizeRoll()
    commit()
$("#bars").onchange = _cbs15d_33
@arrow
def _cbs15d_34(e):
    proj.name = e.target.value
    clearTimeout(saveT)
    saveT = setTimeout(autosave, 700)
$("#title").oninput = _cbs15d_34
@arrow
def _cbs15d_35(e):
    S.grid = +e.target.value
    dirty = True
$("#grid").onchange = _cbs15d_35
@arrow
def _cbs15d_36(e):
    S.vel = +e.target.value
    any = False
    for n in S.notes:
        n.v = S.vel
        any = True
    if any:
        dirty = True
$("#vel").oninput = _cbs15d_36
@arrow
def _cbs15d_37():
    if S.notes.size:
        commit()
$("#vel").onchange = _cbs15d_37
@arrow
def _cbs15d_38():
    S.lock = not S.lock
    $("#lockscale").classList.toggle("on", S.lock)
    if S.lock and (not S.scale):
        toast("Pick a key and a scale first!")
$("#lockscale").onclick = _cbs15d_38
@arrow
def _cbs15d_39(e):
    S.chord = +e.target.value
$("#chord").onchange = _cbs15d_39
js(r"""$$('#tools button').forEach((b) => (b.onclick = () => setTool(b.dataset.tool)));""")
@arrow
def _cbs15d_40(n):
    S.tool = n
    $$("#tools button").forEach(lambda b: b.classList.toggle("on", b.dataset.tool == n))
setTool = _cbs15d_40
@arrow
def _cbs15d_41(n, i):
    $("#key").insertAdjacentHTML("beforeend", ((("<option value=\"" + i) + "\">") + n) + "</option>")
A.NOTE_NAMES.forEach(_cbs15d_41)
Object.keys(SCALES).forEach(lambda n: $("#scale").insertAdjacentHTML("beforeend", ("<option>" + n) + "</option>"))
@arrow
def _cbs15d_42(e):
    S.key = +e.target.value
    dirty = True
$("#key").onchange = _cbs15d_42
@arrow
def _cbs15d_43(e):
    S.scale = SCALES[e.target.value]
    dirty = True
$("#scale").onchange = _cbs15d_43
# ---------- computer + on-screen keyboard ----------
KEYMAP = {"a": 0, "w": 1, "s": 2, "e": 3, "d": 4, "f": 5, "t": 6, "g": 7, "y": 8, "h": 9, "u": 10, "j": 11, "k": 12, "o": 13, "l": 14, "p": 15, ";": 16, "'": 17}
DRUMKEYS = {"a": 0, "s": 1, "d": 2, "f": 3, "g": 4, "h": 5}
liveNotes = new Map()
def liveOn(id, midi):
    t = track()
    if (not t) or liveNotes.has(id):
        return
    A.ctx()
    stop = A.fire(t, midi, 1.6, 0.8)
    heldKeys.add(midi)
    rec = {"s": Math.max(0, snapB(A.beat(), False)), "p": midi, "v": 0.8, "l": S.grid} if (S.rec and A.state.playing) else None
    if rec:
        t.notes.push(rec)
    liveNotes.set(id, {"stop": stop, "midi": midi, "rec": rec, "t0": A.beat()})
    dirty = True
    drawKb()
def liveOff(id):
    l = liveNotes.get(id)
    if not l:
        return
    liveNotes.delete(id)
    l.stop and l.stop()
    heldKeys.delete(l.midi)
    if l.rec:
        l.rec.l = Math.max(S.grid, snapB(Math.max(0, A.beat() - l.rec.s), False))
        commit()
    dirty = True
    drawKb()
kb = $("#kb")
kg = kb.getContext("2d")
K0 = 36
K1 = 96
# C2 .. C7
WHITE = []
cfor let m = K0; m <= K1; m += 1:
    if not BLACK.includes(m % 12):
        WHITE.push(m)
kW = 0
kH = 0
def keyRect(m):
    ww = kW / WHITE.length
    if not BLACK.includes(m % 12):
        const i = WHITE.indexOf(m)
        return {"x": i * ww, "y": 0, "w": ww, "h": kH, "black": False}
    const i = WHITE.indexOf(m - 1)
    return {"x": ((i + 1) * ww) - (ww * 0.3), "y": 0, "w": ww * 0.6, "h": kH * 0.62, "black": True}
def drawKb():
    d = Math.min(2, window.devicePixelRatio or 1)
    rc = kb.getBoundingClientRect()
    kW = rc.width
    kH = rc.height
    if not kW:
        return
    kb.width = kW * d
    kb.height = kH * d
    kg.setTransform(d, 0, 0, d, 0, 0)
    kg.clearRect(0, 0, kW, kH)
    dr = drum()
    dk = [] if dr else None
    @arrow
    def _cbs15d_44(black):
        cfor let m = K0; m <= K1; m += 1:
            if BLACK.includes(m % 12) != black:
                continue
            const r = keyRect(m)
            const on = heldKeys.has(m)
            kg.fillStyle = "#fdba74" if on else ("#0f172a" if black else "#ffffff")
            kg.strokeStyle = "rgba(100,116,139,.55)"
            rr2(r.x, r.y, r.w, r.h, 5)
            kg.fill()
            if not black:
                kg.stroke()
            if (not black) and ((m % 12) == 0):
                kg.fillStyle = "#0891b2"
                kg.font = "800 11px Inter, sans-serif"
                kg.fillText(A.noteName(m), r.x + 4, r.h - 8)
            if S.scale and (not dr):
                const rel = (((m - S.key) % 12) + 12) % 12
                if S.scale.includes(rel):
                    kg.fillStyle = "#f97316" if (rel == 0) else "#22d3ee"
                    kg.beginPath()
                    kg.arc(r.x + (r.w / 2), (r.h - 10) if black else (r.h - 24), 3.2, 0, 7)
                    kg.fill()
    pass_ = _cbs15d_44
    if not dr:
        pass_(False)
        pass_(True)
    if dr:
        kg.fillStyle = "#0c4a6e"
        kg.font = "700 13px Inter, sans-serif"
        const w = kW / 6
        @arrow
        def _cbs15d_45(x, i):
            kg.fillStyle = "#fdba74" if heldKeys.has(i) else ("#fff1e3" if (i % 2) else "#e8fcfe")
            rr2((i * w) + 4, 6, w - 8, kH - 12, 12)
            kg.fill()
            kg.strokeStyle = "rgba(6,182,212,.35)"
            kg.stroke()
            kg.fillStyle = "#0c4a6e"
            kg.fillText(((x.label + "  (") + "ASDFGH"[i]) + ")", (i * w) + 18, (kH / 2) + 4)
        A.DRUMS.forEach(_cbs15d_45)
@arrow
def _cbs15d_46(x, y, w, h, r):
    kg.beginPath()
    kg.moveTo(x, y)
    kg.lineTo(x + w, y)
    kg.lineTo(x + w, (y + h) - r)
    kg.arcTo(x + w, y + h, (x + w) - r, y + h, r)
    kg.lineTo(x + r, y + h)
    kg.arcTo(x, y + h, x, (y + h) - r, r)
    kg.closePath()
rr2 = _cbs15d_46
def kbHit(e):
    rc = kb.getBoundingClientRect()
    x = e.clientX - rc.left
    y = e.clientY - rc.top
    if drum():
        return Math.min(5, Math.floor(x / (kW / 6)))
    cfor let m = K0; m <= K1; m += 1:
        if BLACK.includes(m % 12):
            const r = keyRect(m)
            if ((x >= r.x) and (x <= (r.x + r.w))) and (y <= r.h):
                return m
    cfor let m = K0; m <= K1; m += 1:
        if not BLACK.includes(m % 12):
            const r = keyRect(m)
            if (x >= r.x) and (x <= (r.x + r.w)):
                return m
    return None
kbDown = None
@arrow
def _cbs15d_47(e):
    kb.setPointerCapture(e.pointerId)
    const m = kbHit(e)
    if m != None:
        kbDown = m
        liveOn("mouse", m)
kb.addEventListener("pointerdown", _cbs15d_47)
@arrow
def _cbs15d_48(e):
    if kbDown == None:
        return
    const m = kbHit(e)
    if (m != None) and (m != kbDown):
        liveOff("mouse")
        kbDown = m
        liveOn("mouse", m)
kb.addEventListener("pointermove", _cbs15d_48)
@arrow
def _cbs15d_49():
    kbDown = None
    liveOff("mouse")
kb.addEventListener("pointerup", _cbs15d_49)
addEventListener("resize", lambda: drawKb())
@arrow
def _cbs15d_50(e):
    tag = (e.target.tagName or "").toLowerCase()
    if (((tag == "input") or (tag == "textarea")) or (tag == "select")) or e.target.isContentEditable:
        if not ((e.key == " ") and (e.target.type == "range")):
            return
    k = e.key.toLowerCase()
    mod = e.ctrlKey or e.metaKey
    if mod:
        if k == "z":
            e.preventDefault()
            redo() if e.shiftKey else undo()
        elif k == "y":
            e.preventDefault()
            redo()
        elif k == "s":
            e.preventDefault()
            saveFile()
        elif k == "e":
            e.preventDefault()
            exportWav()
        elif k == "a":
            e.preventDefault()
            const t = track()
            if t:
                t.notes.forEach(lambda n: S.notes.add(n))
                dirty = True
        elif k == "d":
            e.preventDefault()
            dupNotes()
        elif k == "c":
            clip = [*S.notes].map(lambda n: {**n})
        elif k == "v":
            pasteNotes()
        return
    if k == " ":
        e.preventDefault()
        play()
        return
    if e.repeat:
        return
    if (k == "delete") or (k == "backspace"):
        const t = track()
        if t and S.notes.size:
            t.notes = t.notes.filter(lambda n: not S.notes.has(n))
            S.notes.clear()
            commit()
            dirty = True
        return
    if k == "home":
        seek(0)
        return
    if k == "z":
        S.kbOct = Math.max(1, S.kbOct - 1)
        toast(("Keyboard octave " + S.kbOct) + "!")
        return
    if k == "x":
        S.kbOct = Math.min(7, S.kbOct + 1)
        toast(("Keyboard octave " + S.kbOct) + "!")
        return
    map = DRUMKEYS if drum() else KEYMAP
    if (k in map) and (not e.shiftKey):
        liveOn("k" + k, map[k] if drum() else (((S.kbOct + 1) * 12) + map[k]))
        return
    if k == "r":
        $("#rec").click()
    elif k == "l":
        $("#loop").click()
    elif k == "m":
        $("#metro").click()
    elif k == "escape":
        S.notes.clear()
        dirty = True
addEventListener("keydown", _cbs15d_50)
@arrow
def _cbs15d_51(e):
    liveOff("k" + e.key.toLowerCase())
addEventListener("keyup", _cbs15d_51)
clip = []
def dupNotes():
    t = track()
    if (not t) or (not S.notes.size):
        return
    ns = [*S.notes]
    a = Math.min(*ns.map(lambda n: n.s))
    b = Math.max(*ns.map(lambda n: n.s + n.l))
    d = Math.ceil((b - a) / 1)
    S.notes.clear()
    for n in ns:
        const c = {**n, "s": n.s + d}
        if c.s < len():
            t.notes.push(c)
            S.notes.add(c)
    commit()
    dirty = True
def pasteNotes():
    t = track()
    if (not t) or (not clip.length):
        return
    a = Math.min(*clip.map(lambda n: n.s))
    at = A.state.from
    S.notes.clear()
    for n in clip:
        const c = {**n, "s": (n.s - a) + at}
        if c.s < len():
            t.notes.push(c)
            S.notes.add(c)
    commit()
    dirty = True
# ---------- left panel ----------
lbody = $("#lbody")
js(r"""$$('#ltabs button').forEach((b) => (b.onclick = () => { S.ltab = b.dataset.t; $$('#ltabs button').forEach((x) => x.classList.toggle('on', x === b)); drawLeft(); }));""")
def addTrack(inst, swap):
    same = proj.tracks.filter(lambda t: t.inst == inst).length
    if swap and track():
        const t = track()
        t.inst = inst
        if (t.name == (A.byId[t.inst] or {}).name) or regex("^[A-Za-z0-9 \\-]+( \\d+)?$", "").test(t.name):
            t.name = A.byId[inst].name
        A.clearCache()
    else:
        const t = newTrack(inst, same + 1)
        t.color = COLORS[proj.tracks.length % COLORS.length]
        proj.tracks.push(t)
        sel = t.id
    commit()
    focusTrack()
    S.ltab = "tracks"
    $$("#ltabs button").forEach(lambda x: x.classList.toggle("on", x.dataset.t == "tracks"))
    changed()
    nt = track()
    if nt and (not (A.byId[nt.inst].kind == "sampler")):
        const stop = A.fire(nt, 0 if (A.byId[nt.inst].kind == "drumkit") else (A.byId[nt.inst].home or 60), 0.8, 0.7)
        stop and setTimeout(lambda: stop(), 600)
filter = ""
def drawLeft():
    if S.ltab == "sounds":
        lbody.innerHTML = ((("<input class=\"srch\" placeholder=\"Search " + A.CATALOG.length) + " sounds\" value=\"") + filter.replace(regex("\"", "g"), "")) + "\"><div class=\"hint\">Click a sound to hear it. Add makes a new track; Swap changes the sound of the selected track.</div>"
        const groups = {}
        js(r"""A.CATALOG.filter((c) => !filter || (c.name + ' ' + c.group + ' ' + c.hint).toLowerCase().includes(filter.toLowerCase())).forEach((c) => (groups[c.group] = groups[c.group] || []).push(c));""")
        forin gname in groups:
            lbody.insertAdjacentHTML("beforeend", ("<div class=\"h\">" + gname) + "</div>")
            for c in groups[gname]:
                lbody.insertAdjacentHTML("beforeend", ((((("<div class=\"snd\" data-id=\"" + c.id) + "\"><b>") + c.name) + "</b><button class=\"add\" data-a=\"add\">Add</button><span>") + c.hint) + "</span></div>")
        const si = $(".srch", lbody)
        @arrow
        def _cbs15d_52():
            filter = si.value
            p = si.selectionStart
            drawLeft()
            n = $(".srch", lbody)
            n.focus()
            n.setSelectionRange(p, p)
        si.oninput = _cbs15d_52
        @arrow
        def _cbs15d_53(r):
            @arrow
            def _cbs15d_54(e):
                const c = A.byId[r.dataset.id]
                if e.target.dataset.a == "add":
                    addTrack(c.id, False)
                    return
                A.ctx()
                tmp = {"id": "_prev", "inst": c.id, "fx": {}, "vol": 0.8, "pan": 0, "notes": []}
                A.updateTracks([tmp])
                st = A.fire(tmp, 0 if (c.kind == "drumkit") else (c.home or 60), 0.8, 0.8)
                st and setTimeout(lambda: st(), 700)
            r.onclick = _cbs15d_54
            r.ondblclick = lambda: addTrack(r.dataset.id, True)
        $$(".snd", lbody).forEach(_cbs15d_53)
        return
    lbody.innerHTML = ""
    @arrow
    def _cbs15d_55(t):
        el = document.createElement("div")
        el.className = "trk" + (" on" if (t.id == sel) else "")
        el.style.setProperty("--c", t.color)
        el.innerHTML = ((((((("<span class=\"dot\"></span><span class=\"nm\"></span><span class=\"ms\"><button class=\"m" + (" on" if t.mute else "")) + "\" title=\"Mute\">M</button><button class=\"s") + (" on" if t.solo else "")) + "\" title=\"Solo\">S</button></span><span class=\"sub\">") + (A.byId[t.inst] or {}).name) + " · ") + t.notes.length) + " notes</span><canvas class=\"mini-roll\" width=\"240\" height=\"22\"></canvas>"
        $(".nm", el).textContent = t.name
        @arrow
        def _cbs15d_56(e):
            if e.target.closest(".ms"):
                return
            sel = t.id
            S.notes.clear()
            changed()
            focusTrack()
        el.onclick = _cbs15d_56
        @arrow
        def _cbs15d_57():
            n = prompt("Track name", t.name)
            if n:
                t.name = n.slice(0, 30)
                commit()
        $(".nm", el).ondblclick = _cbs15d_57
        @arrow
        def _cbs15d_58():
            t.mute = not t.mute
            changed()
            commit()
        $(".ms .m", el).onclick = _cbs15d_58
        @arrow
        def _cbs15d_59():
            t.solo = not t.solo
            changed()
            commit()
        $(".ms .s", el).onclick = _cbs15d_59
        lbody.appendChild(el)
        miniRoll($("canvas", el), t)
    proj.tracks.forEach(_cbs15d_55)
    add = document.createElement("div")
    add.className = "addrow"
    add.textContent = "+ Add a sound"
    @arrow
    def _cbs15d_60():
        S.ltab = "sounds"
        $$("#ltabs button").forEach(lambda x: x.classList.toggle("on", x.dataset.t == "sounds"))
        drawLeft()
    add.onclick = _cbs15d_60
    lbody.appendChild(add)
def miniRoll(c, t):
    x = c.getContext("2d")
    x.clearRect(0, 0, c.width, c.height)
    if not t.notes.length:
        return
    ps = t.notes.map(lambda n: n.p)
    lo = Math.min(*ps)
    hi = Math.max(*ps)
    rng = Math.max(6, (hi - lo) + 1)
    x.fillStyle = t.color
    for n in t.notes:
        x.fillRect((n.s / len()) * c.width, (c.height - 3) - (((n.p - lo) / rng) * (c.height - 6)), Math.max(1.5, (n.l / len()) * c.width), 3)
# ---------- right panel ----------
rbody = $("#rbody")
js(r"""$$('#rtabs button').forEach((b) => (b.onclick = () => { S.rtab = b.dataset.t; $$('#rtabs button').forEach((x) => x.classList.toggle('on', x === b)); drawRight(); }));""")
def slider(label, val, min, max, step, on, done, fmt):
    w = document.createElement("div")
    w.className = "sw"
    fmt = fmt or (lambda v: (+v).toFixed(2))
    w.innerHTML = ((((((((((("<span>" + label) + "</span><input type=\"range\" min=\"") + min) + "\" max=\"") + max) + "\" step=\"") + step) + "\" value=\"") + val) + "\"><output>") + fmt(val)) + "</output>"
    r = $("input", w)
    o = $("output", w)
    @arrow
    def _cbs15d_61():
        o.textContent = fmt(r.value)
        on(+r.value)
    r.oninput = _cbs15d_61
    r.onchange = lambda: done(+r.value)
    return w
def drawRight():
    t = track()
    rbody.innerHTML = ""
    if S.rtab == "mixer":
        @arrow
        def _cbs15d_62(x):
            const m = document.createElement("div")
            m.className = "mx"
            m.style.setProperty("--c", x.color)
            m.innerHTML = ((((("<span class=\"dot\"></span><span class=\"nm\"></span><button class=\"ms-b m" + (" on" if x.mute else "")) + "\">M</button><button class=\"ms-b s") + (" on" if x.solo else "")) + "\">S</button><input type=\"range\" min=\"0\" max=\"1.2\" step=\"0.01\" value=\"") + x.vol) + "\"><div class=\"meter\"><i></i></div>"
            $(".nm", m).textContent = x.name
            @arrow
            def _cbs15d_63():
                x.mute = not x.mute
                changed()
                commit()
            $(".m", m).onclick = _cbs15d_63
            @arrow
            def _cbs15d_64():
                x.solo = not x.solo
                changed()
                commit()
            $(".s", m).onclick = _cbs15d_64
            r = $("input", m)
            @arrow
            def _cbs15d_65():
                x.vol = +r.value
                A.updateTracks(proj.tracks)
            r.oninput = _cbs15d_65
            r.onchange = lambda: commit()
            x._m = $(".meter i", m)
            rbody.appendChild(m)
        proj.tracks.forEach(_cbs15d_62)
        const mm = document.createElement("div")
        mm.innerHTML = "<div class=\"h\" style=\"margin-top:16px\">Master</div>"
        rbody.appendChild(mm)
        @arrow
        def _cbs15d_66():
            pass
        rbody.appendChild(slider("Volume", 0.9, 0, 1.2, 0.01, lambda v: A.setMaster(v), _cbs15d_66))
        return
    if not t:
        rbody.innerHTML = "<div class=\"hint\">No track yet. Open the Sounds tab and add one!</div>"
        return
    c = A.byId[t.inst] or {}
    rbody.insertAdjacentHTML("beforeend", ((("<h3 class=\"rtitle\"></h3><div class=\"hint\"><b>" + c.name) + "</b> · ") + (c.hint or "")) + "</div>")
    $(".rtitle", rbody).textContent = t.name
    row = document.createElement("div")
    row.className = "row"
    row.innerHTML = ((("<button class=\"btn\" data-a=\"swap\">Change sound</button><button class=\"btn\" data-a=\"dup\" title=\"Duplicate this track\">" + svg("copy")) + "</button><button class=\"btn\" data-a=\"del\" title=\"Delete this track\">") + svg("trash")) + "</button>"
    rbody.appendChild(row)
    @arrow
    def _cbs15d_67(e):
        a = e.target.closest("button")
        if not a:
            return
        if a.dataset.a == "swap":
            S.ltab = "sounds"
            $$("#ltabs button").forEach(lambda x: x.classList.toggle("on", x.dataset.t == "sounds"))
            drawLeft()
        elif a.dataset.a == "dup":
            const d = JSON.parse(JSON.stringify(t))
            d.id = uid()
            d.name = t.name + " copy"
            proj.tracks.splice(proj.tracks.indexOf(t) + 1, 0, d)
            sel = d.id
            commit()
            changed()
        elif a.dataset.a == "del":
            A.dropTrack(t)
            proj.tracks.splice(proj.tracks.indexOf(t), 1)
            sel = proj.tracks[0].id if proj.tracks[0] else None
            S.notes.clear()
            commit()
            changed()
            focusTrack()
    row.onclick = _cbs15d_67
    pk = document.createElement("div")
    pk.className = "pick"
    @arrow
    def _cbs15d_68(col):
        b = document.createElement("button")
        b.style.setProperty("--c", col)
        b.className = "on" if (col == t.color) else ""
        @arrow
        def _cbs15d_69():
            t.color = col
            commit()
        b.onclick = _cbs15d_69
        pk.appendChild(b)
    COLORS.forEach(_cbs15d_68)
    rbody.appendChild(pk)
    rbody.insertAdjacentHTML("beforeend", "<div class=\"h\">Level</div>")
    @arrow
    def _cbs15d_70(v):
        t.vol = v
        A.updateTracks(proj.tracks)
    rbody.appendChild(slider("Volume", t.vol, 0, 1.2, 0.01, _cbs15d_70, lambda: commit()))
    @arrow
    def _cbs15d_71(v):
        t.pan = v
        A.updateTracks(proj.tracks)
    rbody.appendChild(slider("Pan", t.pan, -1, 1, 0.01, _cbs15d_71, lambda: commit(), lambda v: ("L" + Math.round((-v) * 100)) if (v < (-0.02)) else (("R" + Math.round(v * 100)) if (v > 0.02) else "C")))
    if c.kind == "sampler":
        rbody.insertAdjacentHTML("beforeend", (((((("<div class=\"h\">Sample</div><div class=\"hint\" id=\"asn\">" + (("Loaded: " + t.assetName) if t.assetName else "No sample yet. Load a sound file or record one!")) + "</div><div class=\"row\"><button class=\"btn\" data-a=\"file\">") + svg("file")) + "Load file</button><button class=\"btn\" data-a=\"mic\">") + svg("mic")) + ("Stop" if recMic else "Record")) + "</button></div>")
        @arrow
        def _cbs15d_72(v):
            t.root = v
        rbody.appendChild(slider("Root note", t.root or 60, 36, 84, 1, _cbs15d_72, lambda: commit(), lambda v: A.noteName(v)))
        rbody.lastElementChild.previousElementSibling
        $$("[data-a=file]", rbody)[0].onclick = lambda: pickFile()
        $$("[data-a=mic]", rbody)[0].onclick = lambda: micToggle()
    rbody.insertAdjacentHTML("beforeend", "<div class=\"h\">Effects (made by Suave)</div>")
    t.fx = t.fx or {}
    for k, label, min, max, step, def_ in A.FX:
        const val = (0 if (def_ == None) else def_) if (t.fx[k] == None) else t.fx[k]
        const fmt = (lambda v: "off" if (v >= 19999) else (Math.round(v) + "")) if (k == "lowpass") else ((lambda v: (v + "") if (+v) else "off") if (k == "bitcrush") else (lambda v: (+v).toFixed(2) if (+v) else "off"))
        @arrow
        def _cbs15d_73(v):
            t.fx[k] = v
        @arrow
        def _cbs15d_74():
            A.clearCache()
            commit()
            st = A.fire(t, 0 if (c.kind == "drumkit") else (c.home or 60), 0.8, 0.7)
            st and setTimeout(lambda: st(), 600)
        rbody.appendChild(slider(label, val, min, max, step, _cbs15d_73, _cbs15d_74, fmt))
    rbody.insertAdjacentHTML("beforeend", "<div class=\"h\">Notes</div>")
    nr = document.createElement("div")
    nr.className = "row"
    nr.innerHTML = "<button class=\"btn\" data-n=\"-12\">-12</button><button class=\"btn\" data-n=\"-1\">-1</button><button class=\"btn\" data-n=\"1\">+1</button><button class=\"btn\" data-n=\"12\">+12</button><button class=\"btn\" data-n=\"clear\">Clear</button>"
    rbody.appendChild(nr)
    @arrow
    def _cbs15d_75(e):
        b = e.target.closest("button")
        if not b:
            return
        if b.dataset.n == "clear":
            if t.notes.length and confirm(("Remove all notes in " + t.name) + "?"):
                t.notes = []
                S.notes.clear()
                commit()
            return
        if drum():
            return
        d = +b.dataset.n
        list = [*S.notes] if S.notes.size else t.notes
        for n in list:
            n.p = Math.max(LO, Math.min(HI, n.p + d))
        commit()
        dirty = True
    nr.onclick = _cbs15d_75
async def pickFile():
    i = document.createElement("input")
    i.type = "file"
    i.accept = "audio/*"
    @arrow
    async def _cbs15d_76():
        f = i.files[0]
        if not f:
            return
        try:
            const b = await A.decode(await f.arrayBuffer())
            setAsset(b, f.name)
        except Exception as e:
            toast("That file could not be read as sound!")
    i.onchange = _cbs15d_76
    i.click()
def setAsset(b, name):
    t = track()
    if not t:
        return
    id = uid()
    A.assets[id] = b
    t.asset = id
    t.assetName = name
    commit()
    changed()
    toast("Sample ready: play it on any note!")
recMic = None
async def micToggle():
    if recMic:
        recMic.stop()
        return
    try:
        const st = await navigator.mediaDevices.getUserMedia({"audio": True})
        const mr = new MediaRecorder(st)
        const parts = []
        mr.ondataavailable = lambda e: parts.push(e.data)
        @arrow
        async def _cbs15d_77():
            st.getTracks().forEach(lambda x: x.stop())
            recMic = None
            drawRight()
            try:
                setAsset(await A.decode(await new Blob(parts).arrayBuffer()), "Microphone")
            except Exception as e:
                toast("The recording could not be read!")
        mr.onstop = _cbs15d_77
        mr.start()
        recMic = mr
        drawRight()
        toast("Recording! Press Stop when you are done!")
    except Exception as e:
        toast("The microphone is not available!")
# ---------- file menu ----------
def saveFile():
    download(fname() + ".audy", fileOut(), "application/json")
    toast(("Saved " + fname()) + ".audy!")
$("#save").onclick = saveFile
@arrow
def _cbs15d_78():
    i = document.createElement("input")
    i.type = "file"
    i.accept = ".audy,application/json"
    @arrow
    async def _cbs15d_79():
        f = i.files[0]
        if not f:
            return
        try:
            await load(await f.text())
            toast(("Opened " + f.name) + "!")
        except Exception as e:
            toast(e.message or "That file could not be opened!")
    i.onchange = _cbs15d_79
    i.click()
$("#open").onclick = _cbs15d_78
@arrow
def _cbs15d_80():
    if proj.tracks.some(lambda t: t.notes.length) and (not confirm("Start a new song? Save the current one first if you want to keep it.")):
        return
    adopt({"name": "Untitled song", "bpm": 110, "bars": 8, "tracks": []})
    S.ltab = "sounds"
    $$("#ltabs button").forEach(lambda x: x.classList.toggle("on", x.dataset.t == "sounds"))
    drawLeft()
$("#new").onclick = _cbs15d_80
@arrow
def _cbs15d_81():
    if proj.tracks.some(lambda t: t.notes.length) and (not confirm("Replace this song with the demo?")):
        return
    adopt(demo())
    toast("The demo song is ready: press Space!")
$("#demo").onclick = _cbs15d_81
async def exportWav():
    if not proj.tracks.some(lambda t: t.notes.length):
        toast("Write some notes first!")
        return
    A.stop()
    toast("Rendering your song with Suave...")
    await new Promise(lambda r: setTimeout(r, 60))
    const m = A.mixdown(proj)
    download(fname() + ".wav", A.wavBytes([m.left, m.right], A.RATE), "audio/wav")
    toast(("Exported " + fname()) + ".wav!")
$("#export").onclick = exportWav
$("#undo").onclick = undo
$("#redo").onclick = redo
# ---------- frame loop ----------
sp = $("#spectrum")
sx = sp.getContext("2d")
fbuf = None
def frame():
    requestAnimationFrame(frame)
    if A.state.playing:
        dirty = True
        const b = A.beat()
        const px = bx(b)
        if (px > (scroller.clientWidth - 30)) or (px < KW):
            scroller.scrollLeft = Math.max(0, (b * S.ppb) - 60)
    const b = A.beat() if A.state.playing else A.state.from
    bar = Math.floor(b / 4) + 1
    bt = Math.floor(b % 4) + 1
    tk = Math.floor((b % 1) * 96)
    $("#time").textContent = (((bar + ".") + bt) + ".") + String(tk).padStart(2, "0")
    if dirty:
        dirty = False
        draw()
    if A.state.playing or sx.k:
        try:
            const an = A.masterAnalyser()
            fbuf = fbuf or new Uint8Array(an.frequencyBinCount)
            an.getByteFrequencyData(fbuf)
            sx.clearRect(0, 0, 220, 40)
            const n = 28
            let any = False
            cfor let i = 0; i < n; i += 1:
                const v = fbuf[Math.floor(Math.pow(i / n, 1.8) * 120) + 1] / 255
                if v > 0.02:
                    any = True
                const h = Math.max(2, v * 38)
                sx.fillStyle = "#22d3ee" if (i < (n / 2)) else "#fb923c"
                sx.fillRect(i * 8, 40 - h, 6, h)
            sx.k = any
        except Exception as e:
            # no audio yet
            pass
        if S.rtab == "mixer":
            for t in proj.tracks:
                if not t._m:
                    continue
                try:
                    const an = A.trackAnalyser(t)
                    const d = new Uint8Array(an.fftSize)
                    an.getByteTimeDomainData(d)
                    let pk = 0
                    cfor let i = 0; i < d.length; i += 1:
                        pk = Math.max(pk, Math.abs(d[i] - 128))
                    t._m.style.width = Math.min(100, (pk / 128) * 140) + "%"
                except Exception as e:
                    # skip
                    pass
# ---------- start ----------
js(r"""(async function boot() {
    $('#roll').classList.add('none'); $('#empty').textContent = 'Loading the Suave sound engine...';
    try { await A.loadSuave(); } catch (e) { $('#empty').textContent = 'The Suave engine could not load: ' + e.message; return; }
    let saved = null; try { saved = await idb('readonly', (s) => s.get('song')); } catch (e) { /* none */ }
    $('#empty').textContent = 'Add a sound from the Sounds tab to start!';
    if (saved) { try { await load(saved); } catch (e) { adopt(demo()); } } else adopt(demo());
    drawKb(); sizeRoll(); focusTrack(); frame(); window.AudyReady = true;
  })();""")
js(r"""window.Audy = { get proj() { return proj; }, S, A, play, track, addTrack, commit, exportWav, demo, adopt };""")
