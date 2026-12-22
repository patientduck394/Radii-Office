# radix: js wrap
# Vida, part 2: the compositor. drawFrame(ctx, T) paints every clip that is on at time T, bottom layer first: media, text, shapes, with keyframes,
# animation presets, fades, effects and blend modes. Also owns the hidden video/audio elements and the audio graph (the same graph feeds export).
js("'use strict'")
V = window.Vida
E = V.EASE
clamp = V.clamp
# ---------- media elements: one hidden <video>/<audio> per clip, so two clips of the same file can sit at different times ----------
els = {}
imgs = {}
@arrow
def _cbi7m5_1(clip):
    a = V.assets[clip.asset]
    if not a:
        return None
    if clip.type == "image":
        if not imgs[a.id]:
            const im = new Image()
            im.src = a.url
            imgs[a.id] = im
        return imgs[a.id]
    if not els[clip.id]:
        const e = document.createElement("audio" if (clip.type == "audio") else "video")
        e.src = a.url
        e.preload = "auto"
        e.playsInline = True
        e.crossOrigin = "anonymous"
        @arrow
        def _cbi7m5_2():
            if V.onSeeked:
                V.onSeeked()
        e.addEventListener("seeked", _cbi7m5_2)
        els[clip.id] = e
        if V.actx:
            wire(clip, e)
    return els[clip.id]
V.mediaEl = _cbi7m5_1
@arrow
def _cbi7m5_3(id):
    e = els[id]
    if e:
        e.pause()
        e.removeAttribute("src")
        del els[id]
    stopVoice(id)
V.dropMedia = _cbi7m5_3
@arrow
def _cbi7m5_4():
    Object.keys(els).forEach(lambda k: els[k].pause())
    Object.keys(voices).forEach(stopVoice)
V.pauseAll = _cbi7m5_4
# ---------- sound clips play from decoded audio, not from a hidden <audio> player ----------
# A browser <audio> player can only guess where a time is inside an MP3 (most songs have no exact seek table), so after you jumped around the song
# started from the wrong place and drifted out of step. A decoded AudioBuffer can start at an exact sample, so the sound stays exactly with the picture.
bufs = {}
voices = {}
# asset id -> AudioBuffer | 'loading' | 'failed'   clip id -> { node, at, off, speed }
def stopVoice(id):
    v = voices[id]
    if not v:
        return
    try:
        v.node.onended = None
        v.node.stop()
    except Exception as e:
        # already stopped
        pass
    try:
        v.node.disconnect()
    except Exception as e:
        # not connected
        pass
    del voices[id]
def bufferOf(a):
    b = bufs[a.id]
    if b and ((typeof(b)) == "object"):
        return b
    if ((not b) and V.actx) and a.blob:
        bufs[a.id] = "loading"
        @arrow
        def _cbi7m5_5(buf):
            bufs[a.id] = buf
            if V.onSeeked:
                V.onSeeked()
        @arrow
        def _cbi7m5_6():
            bufs[a.id] = "failed"
        a.blob.arrayBuffer().then(lambda ab: V.actx.decodeAudioData(ab)).then(_cbi7m5_5).catch(_cbi7m5_6)
    return None
# every sound has a high-pass and a low-pass filter after its volume (clip.hp = lowest pitch let through, clip.lp = highest; no value = off)
filt = {}
def chain(clip, g):
    f = filt[clip.id]
    if f:
        return f
    hp = V.actx.createBiquadFilter()
    lp = V.actx.createBiquadFilter()
    hp.type = "highpass"
    lp.type = "lowpass"
    hp.Q.value = 0.707
    lp.Q.value = 0.707
    hp.frequency.value = 10
    lp.frequency.value = Math.min(22000, V.actx.sampleRate / 2)
    g.connect(hp)
    hp.connect(lp)
    lp.connect(V.master)
    f = filt[clip.id] = {"hp": hp, "lp": lp}
    return f
V.FILTER_MIN = 20
V.FILTER_MAX = 20000
def setFilter(clip, tl):
    f = filt[clip.id]
    if not f:
        return
    top = Math.min(22000, V.actx.sampleRate / 2)
    hv = V.valueAt(clip, "hp", tl)
    lv = V.valueAt(clip, "lp", tl)
    h = Math.min(hv, top) if (hv > V.FILTER_MIN) else 10
    l = Math.min(Math.max(lv, 10), top) if ((lv > 0) and (lv < V.FILTER_MAX)) else top
    t = V.actx.currentTime
    f.hp.frequency.setTargetAtTime(h, t, 0.01)
    f.lp.frequency.setTargetAtTime(l, t, 0.01)
# returns true when the sound is handled here (false = fall back to the <audio> player, for example when the file cannot be decoded)
def syncSound(clip, a, on, playing, want, vol, speed, tl):
    if ((not V.actx) or (not a)) or (not a.blob):
        return False
    if (not on) or (not playing):
        stopVoice(clip.id)
        return bufs[a.id] != "failed"
    if speed < 0.0625:
        stopVoice(clip.id)
        return True
    # a frozen frame makes no sound
    buf = bufferOf(a)
    if not buf:
        return bufs[a.id] == "loading"
    # still decoding: quiet for a moment
    g = gains[clip.id]
    if not g:
        g = V.actx.createGain()
        gains[clip.id] = g
    chain(clip, g)
    setFilter(clip, tl)
    g.gain.value = vol
    v = voices[clip.id]
    if v and (v.speed != speed):
        const now = V.actx.currentTime
        v.off += (now - v.at) * v.speed
        v.at = now
        v.speed = speed
        v.node.playbackRate.value = speed
    # the speed changed: carry on at the new one
    if v and (Math.abs((v.off + ((V.actx.currentTime - v.at) * v.speed)) - want) > 0.06):
        stopVoice(clip.id)
        v = None
    # you jumped
    if not v:
        if want >= buf.duration:
            return True
        const node = V.actx.createBufferSource()
        node.buffer = buf
        node.playbackRate.value = speed
        node.connect(g)
        const off = Math.max(0, want)
        node.start(0, off)
        v = voices[clip.id] = {"node": node, "at": V.actx.currentTime, "off": off, "speed": speed}
        @arrow
        def _cbi7m5_7():
            if voices[clip.id] and (voices[clip.id].node == node):
                del voices[clip.id]
        node.onended = _cbi7m5_7
    return True
V.sound = {"voices": voices, "bufs": bufs}
# ---------- audio graph: element -> gain -> master -> speakers and the export recorder ----------
gains = {}
# the audio graph is made once (quietly, without needing a click) so sounds can be decoded ahead of time; playing or exporting then wakes it up
def ensureCtx():
    if V.actx:
        return True
    AC = window.AudioContext or window.webkitAudioContext
    if not AC:
        return False
    V.actx = new AC()
    V.master = V.actx.createGain()
    V.master.connect(V.actx.destination)
    V.recDest = V.actx.createMediaStreamDestination()
    V.master.connect(V.recDest)
    @arrow
    def _cbi7m5_8(c):
        e = els[c.id]
        if e:
            wire(c, e)
    V.proj.clips.forEach(_cbi7m5_8)
    return True
@arrow
def _cbi7m5_9():
    if not ensureCtx():
        return
    if V.actx.state == "suspended":
        V.actx.resume()
V.initAudio = _cbi7m5_9
@arrow
def _cbi7m5_10():
    @arrow
    def _cbi7m5_11(c):
        if c.type != "audio":
            return
        a = V.assets[c.asset]
        if ((a and a.blob) and (not bufs[a.id])) and ensureCtx():
            bufferOf(a)
    V.proj.clips.forEach(_cbi7m5_11)
V.prefetchSound = _cbi7m5_10
def wire(clip, e):
    if gains[clip.id] or (not V.actx):
        return
    try:
        const s = V.actx.createMediaElementSource(e)
        const g = V.actx.createGain()
        s.connect(g)
        gains[clip.id] = g
        chain(clip, g)
    except Exception as x:
        pass
# ---------- animation presets (an "in" at the start of the clip, an "out" at the end) ----------
V.ANIMS = [["none", "None"], ["fade", "Fade"], ["slideUp", "Slide up"], ["slideDown", "Slide down"], ["slideLeft", "Slide from left"], ["slideRight", "Slide from right"], ["pop", "Pop"], ["zoomIn", "Zoom in"], ["zoomOut", "Zoom out"], ["spin", "Spin"], ["blur", "Blur"], ["drop", "Drop and bounce"], ["typewriter", "Typewriter"]]
V.LOOPS = [["none", "None"], ["float", "Float"], ["pulse", "Pulse"], ["wiggle", "Wiggle"], ["spinSlow", "Slow spin"]]
# returns the extra offset/scale/etc. for an animation at progress p (0 = hidden, 1 = settled); out = true flips the direction
def animMods(kind, p, W, H):
    m = {"dx": 0, "dy": 0, "s": 1, "o": 1, "r": 0, "b": 0, "ch": 1}
    if (kind == "none") or (p >= 1):
        return m
    e = E.easeOut(p)
    switch kind:
        case "fade":
            m.o = p
            break
        case "slideUp":
            m.dy = ((1 - e) * H) * 0.12
            m.o = clamp(p * 2.2, 0, 1)
            break
        case "slideDown":
            m.dy = ((-(1 - e)) * H) * 0.12
            m.o = clamp(p * 2.2, 0, 1)
            break
        case "slideLeft":
            m.dx = ((-(1 - e)) * W) * 0.18
            m.o = clamp(p * 2.2, 0, 1)
            break
        case "slideRight":
            m.dx = ((1 - e) * W) * 0.18
            m.o = clamp(p * 2.2, 0, 1)
            break
        case "pop":
            m.s = 0.2 + (0.8 * E.backOut(p))
            m.o = clamp(p * 4, 0, 1)
            break
        case "zoomIn":
            m.s = 0.6 + (0.4 * e)
            m.o = clamp(p * 2, 0, 1)
            break
        case "zoomOut":
            m.s = 1.5 - (0.5 * e)
            m.o = clamp(p * 2, 0, 1)
            break
        case "spin":
            m.r = (-(1 - e)) * 200
            m.s = 0.2 + (0.8 * e)
            m.o = clamp(p * 2.5, 0, 1)
            break
        case "blur":
            m.b = (1 - e) * 22
            m.o = clamp(p * 2, 0, 1)
            break
        case "drop":
            m.dy = ((-(1 - E.bounce(p))) * H) * 0.3
            m.o = clamp(p * 6, 0, 1)
            break
        case "typewriter":
            m.ch = p
            break
    return m
mix = lambda a, b: {"dx": a.dx + b.dx, "dy": a.dy + b.dy, "s": a.s * b.s, "o": a.o * b.o, "r": a.r + b.r, "b": a.b + b.b, "ch": Math.min(a.ch, b.ch)}
def loopMods(kind, tl):
    m = {"dx": 0, "dy": 0, "s": 1, "o": 1, "r": 0, "b": 0, "ch": 1}
    if kind == "float":
        m.dy = Math.sin(tl * 2.2) * 10
    elif kind == "pulse":
        m.s = 1 + (Math.sin(tl * 5) * 0.035)
    elif kind == "wiggle":
        m.r = Math.sin(tl * 9) * 3
    elif kind == "spinSlow":
        m.r = tl * 40
    return m
# ---------- one clip's state at time T: keyframes + presets + fades ----------
@arrow
def _cbi7m5_12(clip, T):
    P = V.proj
    tl = T - clip.start
    d = clip.dur
    ad = Math.min(clip.animDur or 0.6, d / 2)
    m = loopMods(clip.loopAnim, tl)
    if (clip.animIn != "none") and (ad > 0):
        m = mix(m, animMods(clip.animIn, clamp(tl / ad, 0, 1), P.w, P.h))
    if (clip.animOut != "none") and (ad > 0):
        m = mix(m, animMods(clip.animOut, clamp((d - tl) / ad, 0, 1), P.w, P.h))
    fade = 1
    if clip.fadeIn > 0:
        fade = Math.min(fade, clamp(tl / clip.fadeIn, 0, 1))
    if clip.fadeOut > 0:
        fade = Math.min(fade, clamp((d - tl) / clip.fadeOut, 0, 1))
    return {"x": V.valueAt(clip, "x", tl) + m.dx, "y": V.valueAt(clip, "y", tl) + m.dy, "sc": V.valueAt(clip, "sc", tl) * m.s, "sx": V.valueAt(clip, "sx", tl), "sy": V.valueAt(clip, "sy", tl), "rot": V.valueAt(clip, "rot", tl) + m.r, "op": (clamp(V.valueAt(clip, "op", tl), 0, 1) * m.o) * fade, "w": V.valueAt(clip, "w", tl) if (clip.type == "shape") else 0, "h": V.valueAt(clip, "h", tl) if (clip.type == "shape") else 0, "blur": m.b, "ch": m.ch, "fade": fade, "tl": tl}
V.stateOf = _cbi7m5_12
# ---------- text and shapes ----------
V.FONTS = [["Sans", "system-ui, -apple-system, \"Segoe UI\", sans-serif"], ["Rounded", "\"Trebuchet MS\", \"Arial Rounded MT Bold\", sans-serif"], ["Serif", "Georgia, \"Times New Roman\", serif"], ["Mono", "ui-monospace, Menlo, Consolas, monospace"], ["Display", "Impact, \"Arial Narrow Bold\", \"Haettenschweiler\", sans-serif"], ["Script", "\"Brush Script MT\", \"Segoe Script\", cursive"]]
if window.RadiiFonts:
    RadiiFonts.attach(V.FONTS)
fontStack = lambda n: (V.FONTS.find(lambda f: f[0] == n) or V.FONTS[0])[1]
V.defaultText = lambda: {"text": "Your text", "font": "Sans", "size": 96, "color": "#ffffff", "bold": True, "italic": False, "align": "center", "stroke": 0, "strokeColor": "#000000", "shadow": 0, "bg": "", "bgPad": 22, "bgRadius": 14, "spacing": 0, "lineH": 1.2}
V.defaultShape = lambda: {"kind": "rect", "w": 360, "h": 220, "fill": "#22d3ee", "fill2": "", "stroke": 0, "strokeColor": "#ffffff", "radius": 0}
mctx = document.createElement("canvas").getContext("2d")
# Keydown text: the real engine draws the text into a picture (made once, kept), and that picture is what the video shows
@arrow
def _cbi7m5_13(clip):
    t = clip.text
    return KDText.cached(String(t.text), {"w": 0, "size": t.size, "color": t.color, "font": fontStack(t.font), "bold": t.bold, "italic": t.italic, "align": t.align, "lh": t.lineH or 1.2, "scale": 2}) if (t.kd and window.KDText) else None
V.kdPic = _cbi7m5_13
@arrow
def _cbi7m5_14(clip):
    t = clip.text
    c = mctx
    kd = V.kdPic(clip)
    if kd:
        const pad = (t.bgPad * 2) if t.bg else 0
        return {"w": Math.max(10, kd.w + pad), "h": Math.max(10, kd.h + pad), "lines": [], "kd": kd}
    c.font = (((("italic " if t.italic else "") + ("800 " if t.bold else "500 ")) + t.size) + "px ") + fontStack(t.font)
    try:
        c.letterSpacing = (t.spacing or 0) + "px"
    except Exception as e:
        pass
    lines = String(t.text).split("\n")
    w = 0
    @arrow
    def _cbi7m5_15(l):
        w = Math.max(w, c.measureText(l).width)
    lines.forEach(_cbi7m5_15)
    return {"w": Math.max(10, w + ((t.bgPad * 2) if t.bg else 0)), "h": Math.max(10, ((lines.length * t.size) * (t.lineH or 1.2)) + ((t.bgPad * 2) if t.bg else 0)), "lines": lines}
V.measureText = _cbi7m5_14
def rr(c, x, y, w, h, r):
    r = Math.min(r, w / 2, h / 2)
    c.beginPath()
    c.moveTo(x + r, y)
    c.arcTo(x + w, y, x + w, y + h, r)
    c.arcTo(x + w, y + h, x, y + h, r)
    c.arcTo(x, y + h, x, y, r)
    c.arcTo(x, y, x + w, y, r)
    c.closePath()
# ---------- gradients for text and shapes, with optional movement ----------
# grad = { on, type: 'linear' | 'radial', angle (0 = left to right, 90 = top to bottom), stops: [[0 to 1, '#hex'], ...], anim: 'none' | 'flow' | 'sweep' | 'rotate' | 'hue' | 'pulse', speed (cycles per second) }
V.GRAD_ANIMS = [["none", "Still"], ["flow", "Flow (scrolls forever)"], ["sweep", "Sweep (back and forth)"], ["rotate", "Spin"], ["hue", "Rainbow shift"], ["pulse", "Pulse (breathes)"]]
V.GRAD_PRESETS = [["Poolside", [[0, "#22d3ee"], [1, "#ff8a1f"]]], ["Sunset", [[0, "#ff5f6d"], [0.55, "#ff9b3d"], [1, "#ffd93d"]]], ["Ocean", [[0, "#0ea5e9"], [1, "#6366f1"]]], ["Neon", [[0, "#f0abfc"], [0.5, "#22d3ee"], [1, "#a3e635"]]], ["Aurora", [[0, "#34d399"], [0.5, "#22d3ee"], [1, "#a78bfa"]]], ["Candy", [[0, "#f472b6"], [1, "#fbbf24"]]], ["Rainbow", [[0, "#ef4444"], [0.2, "#f59e0b"], [0.4, "#84cc16"], [0.6, "#06b6d4"], [0.8, "#6366f1"], [1, "#ec4899"]]], ["Steel", [[0, "#f1f5f9"], [0.5, "#94a3b8"], [1, "#475569"]]]]
V.defaultGrad = lambda a, b: {"on": True, "type": "linear", "angle": 90, "stops": [[0, a or "#22d3ee"], [1, b or "#ff8a1f"]], "anim": "none", "speed": 0.5}
@arrow
def _cbi7m5_16(c):
    m = regex("^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$", "i").exec(String(c or ""))
    if not m:
        return [255, 255, 255, 1]
    h = m[1]
    if h.length == 3:
        h = h.replace(regex("(.)", "g"), "$1$1")
    n = parseInt(h.slice(0, 6), 16)
    return [n >> 16, (n >> 8) & 255, n & 255, (parseInt(h.slice(6), 16) / 255) if (h.length == 8) else 1]
hexParts = _cbi7m5_16
# the same color with its hue turned by deg degrees (stays a #rrggbbaa so the canvas reads it everywhere)
@arrow
def _cbi7m5_17(c, deg):
    p = hexParts(c)
    r = p[0] / 255
    g = p[1] / 255
    b = p[2] / 255
    mx = Math.max(r, g, b)
    mn = Math.min(r, g, b)
    d = mx - mn
    l = (mx + mn) / 2
    h = 0
    s = 0
    if d:
        s = d / (1 - Math.abs((2 * l) - 1))
        h = (((g - b) / d) % 6) if (mx == r) else ((((b - r) / d) + 2) if (mx == g) else (((r - g) / d) + 4))
        h *= 60
    h = (((h + deg) % 360) + 360) % 360
    k = lambda n: (n + (h / 30)) % 12
    a = s * Math.min(l, 1 - l)
    f = lambda n: l - (a * Math.max(-1, Math.min(k(n) - 3, Math.min(9 - k(n), 1))))
    x = lambda v: ("0" + Math.round(v * 255).toString(16)).slice(-2)
    return ((("#" + x(f(0))) + x(f(8))) + x(f(4))) + (x(p[3]) if (p[3] < 1) else "")
V.hueShift = _cbi7m5_17
# a canvas gradient for a box of w by h centered on 0,0, at t seconds into the clip
@arrow
def _cbi7m5_18(c, g, w, h, t):
    anim = g.anim or "none"
    sp = 0.5 if (g.speed == None) else g.speed
    t = t or 0
    stops = (g.stops if (g.stops and g.stops.length) else [[0, "#22d3ee"], [1, "#ff8a1f"]]).map(lambda q: [clamp((+q[0]) or 0, 0, 1), q[1]]).sort(lambda a, b: a[0] - b[0])
    if anim == "hue":
        stops = stops.map(lambda q: [q[0], V.hueShift(q[1], (t * sp) * 360)])
    let gr
    if g.type == "radial":
        const R = Math.hypot(w, h) / 2
        let cx = 0
        let cy = 0
        let k = 1
        if ((anim == "pulse") or (anim == "flow")) or (anim == "sweep"):
            k = 0.72 + (0.28 * Math.sin(((t * sp) * Math.PI) * 2))
        elif anim == "rotate":
            const a = ((t * sp) * Math.PI) * 2
            cx = (Math.cos(a) * w) * 0.22
            cy = (Math.sin(a) * h) * 0.22
        gr = c.createRadialGradient(cx, cy, 0, cx, cy, Math.max(1, R * k))
    else:
        const ang = (((g.angle or 0) + (((t * sp) * 360) if (anim == "rotate") else 0)) * Math.PI) / 180
        const dx = Math.cos(ang)
        const dy = Math.sin(ang)
        const L = Math.max(1, Math.abs(w * dx) + Math.abs(h * dy))
        if anim == "flow":
            # one period is the colors out and back, so the end meets the start and the scroll never jumps
            const ph = (t * sp) % 1
            const a0 = ((-L) / 2) + ((ph - 1) * L)
            const a1 = a0 + (2 * L)
            gr = c.createLinearGradient(dx * a0, dy * a0, dx * a1, dy * a1)
            const per = stops.map(lambda q: [q[0] / 2, q[1]]).concat(stops.slice().reverse().map(lambda q: [1 - (q[0] / 2), q[1]]))
            cfor let k = 0; k < 2; k += 1:
                per.forEach(lambda q: gr.addColorStop(clamp((k + q[0]) / 2, 0, 1), q[1]))
            return gr
        let shift = 0
        if anim == "sweep":
            const u = (t * sp) % 1
            const tri = (u * 2) if (u < 0.5) else (2 - (u * 2))
            shift = ((tri - 0.5) * L) * 0.9
        gr = c.createLinearGradient(dx * (((-L) / 2) + shift), dy * (((-L) / 2) + shift), dx * ((L / 2) + shift), dy * ((L / 2) + shift))
    stops.forEach(lambda q: gr.addColorStop(q[0], q[1]))
    return gr
V.gradient = _cbi7m5_18
def drawText(c, clip, ch):
    t = clip.text
    mm = V.measureText(clip)
    clip.p.w = mm.w
    clip.p.h = mm.h
    c.font = (((("italic " if t.italic else "") + ("800 " if t.bold else "500 ")) + t.size) + "px ") + fontStack(t.font)
    try:
        c.letterSpacing = (t.spacing or 0) + "px"
    except Exception as e:
        pass
    if t.bg:
        c.fillStyle = t.bg
        rr(c, (-mm.w) / 2, (-mm.h) / 2, mm.w, mm.h, t.bgRadius)
        c.fill()
    if mm.kd:
        if t.shadow:
            c.shadowColor = "rgba(0,0,0,.55)"
            c.shadowBlur = t.shadow
            c.shadowOffsetY = t.shadow / 3
        c.drawImage(mm.kd.canvas, (-mm.kd.w) / 2, (-mm.kd.h) / 2, mm.kd.w, mm.kd.h)
        c.shadowColor = "transparent"
        return
    c.textBaseline = "middle"
    c.textAlign = t.align
    lh = t.size * (t.lineH or 1.2)
    x0 = (((-mm.w) / 2) + (t.bgPad if t.bg else 0)) if (t.align == "left") else (((mm.w / 2) - (t.bgPad if t.bg else 0)) if (t.align == "right") else 0)
    left = Math.ceil(mm.lines.join("").length * ch)
    @arrow
    def _cbi7m5_19(l, i):
        if left <= 0:
            return
        s = l.slice(0, left)
        left -= l.length
        y = (((-mm.h) / 2) + (t.bgPad if t.bg else 0)) + (lh * (i + 0.5))
        if t.shadow:
            c.shadowColor = "rgba(0,0,0,.55)"
            c.shadowBlur = t.shadow
            c.shadowOffsetY = t.shadow / 3
        if t.stroke > 0:
            c.lineWidth = t.stroke
            c.strokeStyle = t.strokeColor
            c.lineJoin = "round"
            c.strokeText(s, x0, y)
        c.fillStyle = V.gradient(c, t.grad, mm.w, mm.h, V._t) if (t.grad and t.grad.on) else t.color
        c.fillText(s, x0, y)
        c.shadowColor = "transparent"
    mm.lines.forEach(_cbi7m5_19)
def shapePath(c, k, w, h, radius):
    x = (-w) / 2
    y = (-h) / 2
    c.beginPath()
    if k == "rect":
        if radius > 0:
            rr(c, x, y, w, h, radius)
            return
        c.rect(x, y, w, h)
    elif k == "circle":
        c.ellipse(0, 0, w / 2, h / 2, 0, 0, Math.PI * 2)
    elif k == "tri":
        c.moveTo(0, y)
        c.lineTo(w / 2, h / 2)
        c.lineTo((-w) / 2, h / 2)
        c.closePath()
    elif k == "star":
        cfor let i = 0; i < 10; i += 1:
            const a = ((-Math.PI) / 2) + ((i * Math.PI) / 5)
            const r = 0.42 if (i % 2) else 1
            c["lineTo" if i else "moveTo"](((Math.cos(a) * r) * w) / 2, ((Math.sin(a) * r) * h) / 2)
        c.closePath()
    elif k == "heart":
        c.moveTo(0, h * 0.5)
        c.bezierCurveTo((-w) * 0.62, h * 0.05, (-w) * 0.4, (-h) * 0.55, 0, (-h) * 0.18)
        c.bezierCurveTo(w * 0.4, (-h) * 0.55, w * 0.62, h * 0.05, 0, h * 0.5)
        c.closePath()
    elif k == "arrow":
        const hw = h * 0.5
        const sh = h * 0.18
        c.moveTo(x, -sh)
        c.lineTo((w / 2) - hw, -sh)
        c.lineTo((w / 2) - hw, -hw)
        c.lineTo(w / 2, 0)
        c.lineTo((w / 2) - hw, hw)
        c.lineTo((w / 2) - hw, sh)
        c.lineTo(x, sh)
        c.closePath()
    elif k == "line":
        c.moveTo(x, 0)
        c.lineTo(-x, 0)
def drawShape(c, clip, sz):
    s = clip.shape
    w = sz.w
    h = sz.h
    shapePath(c, s.kind, w, h, s.radius)
    if s.kind != "line":
        if s.grad and s.grad.on:
            c.fillStyle = V.gradient(c, s.grad, w, h, V._t)
        elif s.fill2:
            const g = c.createLinearGradient((-w) / 2, (-h) / 2, w / 2, h / 2)
            g.addColorStop(0, s.fill)
            g.addColorStop(1, s.fill2)
            c.fillStyle = g
        else:
            c.fillStyle = s.fill
        c.fill()
    if (s.stroke > 0) or (s.kind == "line"):
        c.lineWidth = Math.max(s.stroke, 6 if (s.kind == "line") else 0)
        c.strokeStyle = s.fill if (s.kind == "line") else s.strokeColor
        c.lineCap = "round"
        c.lineJoin = "round"
        c.stroke()
@arrow
def _cbi7m5_20(fx, extraBlur):
    f = []
    if fx.brightness != 1:
        f.push(("brightness(" + fx.brightness) + ")")
    if fx.contrast != 1:
        f.push(("contrast(" + fx.contrast) + ")")
    if fx.saturate != 1:
        f.push(("saturate(" + fx.saturate) + ")")
    bl = (fx.blur or 0) + (extraBlur or 0)
    if bl > 0:
        f.push(("blur(" + bl) + "px)")
    if fx.hue:
        f.push(("hue-rotate(" + fx.hue) + "deg)")
    if fx.grayscale:
        f.push(("grayscale(" + fx.grayscale) + ")")
    if fx.sepia:
        f.push(("sepia(" + fx.sepia) + ")")
    if fx.invert:
        f.push(("invert(" + fx.invert) + ")")
    return f.join(" ") if f.length else "none"
filterOf = _cbi7m5_20
# natural size of a clip's picture on the canvas (before scale)
# the crop of a clip (fractions cut from each side), or null when it is not cropped
@arrow
def _cbi7m5_21(clip):
    k = clip.crop
    if (not k) or ((clip.type != "image") and (clip.type != "video")):
        return None
    l = clamp(k.l or 0, 0, 0.95)
    t = clamp(k.t or 0, 0, 0.95)
    rr_ = clamp(k.r or 0, 0, 0.95 - l)
    b = clamp(k.b or 0, 0, 0.95 - t)
    return {"l": l, "t": t, "r": rr_, "b": b} if (((l or t) or rr_) or b) else None
V.cropOf = _cbi7m5_21
@arrow
def _cbi7m5_22(clip):
    if clip.type == "text":
        const m = V.measureText(clip)
        return {"w": m.w, "h": m.h}
    if clip.type == "shape":
        return {"w": clip.shape.w, "h": clip.shape.h}
    if clip.type == "solid":
        return {"w": V.proj.w, "h": V.proj.h}
    a = V.assets[clip.asset]
    if (not a) or (not a.w):
        return {"w": V.proj.w, "h": V.proj.h}
    k = Math.min(V.proj.w / a.w, V.proj.h / a.h)
    return {"w": a.w * k, "h": a.h * k}
V.sizeOf = _cbi7m5_22
# ---------- the frame ----------
@arrow
def _cbi7m5_23(c, T, o):
    o = o or {}
    P = V.proj
    const ox = V._ox or 0
    const oy = V._oy or 0
    # while the camera is moving the picture, the scene is drawn on a bigger canvas so what sits outside the frame can come into view
    c.setTransform(1, 0, 0, 1, ox, oy)
    c.globalAlpha = 1
    c.globalCompositeOperation = "source-over"
    c.filter = "none"
    c.fillStyle = P.bg
    c.fillRect(-ox, -oy, P.w + (2 * ox), P.h + (2 * oy))
    cfor let ti = P.tracks.length - 1; ti >= 0; ti -= 1:
        const tr = P.tracks[ti]
        if tr.hidden:
            continue
        for clip in P.clips:
            if (((clip.track != ti) or (clip.type == "audio")) or (T < clip.start)) or (T >= (clip.start + clip.dur)):
                continue
            const st = V.stateOf(clip, T)
            if st.op <= 0.001:
                continue
            const sz = {"w": Math.max(2, st.w), "h": Math.max(2, st.h)} if (clip.type == "shape") else V.sizeOf(clip)
            clip._b = {"x": st.x, "y": st.y, "w": sz.w, "h": sz.h, "sc": st.sc, "sx": st.sx, "sy": st.sy, "rot": st.rot}
            const cp = V.cropOf(clip)
            # a cropped picture: the box you grab is only the part that stays, still sitting where it was
            if cp:
                const ca = (st.rot * Math.PI) / 180
                const ox = ((((cp.l - cp.r) / 2) * sz.w) * st.sc) * st.sx
                const oy = ((((cp.t - cp.b) / 2) * sz.h) * st.sc) * st.sy
                clip._b.x += (ox * Math.cos(ca)) - (oy * Math.sin(ca))
                clip._b.y += (ox * Math.sin(ca)) + (oy * Math.cos(ca))
                clip._b.w = sz.w * ((1 - cp.l) - cp.r)
                clip._b.h = sz.h * ((1 - cp.t) - cp.b)
            c.save()
            c.globalAlpha = st.op
            c.globalCompositeOperation = clip.blend or "source-over"
            c.filter = filterOf(V.fxAt(clip, T - clip.start), st.blur)
            c.translate(st.x, st.y)
            c.rotate((st.rot * Math.PI) / 180)
            c.scale(st.sc * st.sx, st.sc * st.sy)
            V._t = T - clip.start
            @arrow
            def _cbi7m5_24(cc):
                if clip.type == "text":
                    drawText(cc, clip, st.ch)
                elif clip.type == "shape":
                    drawShape(cc, clip, sz)
                elif clip.type == "solid":
                    cc.fillStyle = clip.color or "#22d3ee"
                    cc.fillRect((-P.w) / 2, (-P.h) / 2, P.w, P.h)
                else:
                    const e = pictureOf(clip)
                    const held = e and (e.tagName == "CANVAS")
                    if e and (held or (((e.videoWidth or e.naturalWidth) > 0) and ((clip.type == "image") or (e.readyState >= 2)))):
                        cc.save()
                        const cp = V.cropOf(clip)
                        const iw = e.width if held else (e.videoWidth or e.naturalWidth)
                        const ih = e.height if held else (e.videoHeight or e.naturalHeight)
                        const rad = Math.max(0, V.valueAt(clip, "round", T - clip.start))
                        if cp:
                            const dx = ((-sz.w) / 2) + (cp.l * sz.w)
                            const dy = ((-sz.h) / 2) + (cp.t * sz.h)
                            const dw = sz.w * ((1 - cp.l) - cp.r)
                            const dh = sz.h * ((1 - cp.t) - cp.b)
                            if (V.cropEdit == clip.id) and (not V.exporting):
                                cc.save()
                                cc.globalAlpha *= 0.3
                                cc.drawImage(e, (-sz.w) / 2, (-sz.h) / 2, sz.w, sz.h)
                                cc.restore()
                            # while you crop, the cut-away part stays visible but faded
                            if rad > 0:
                                rr(cc, dx, dy, dw, dh, rad)
                                cc.clip()
                            cc.drawImage(e, cp.l * iw, cp.t * ih, iw * ((1 - cp.l) - cp.r), ih * ((1 - cp.t) - cp.b), dx, dy, dw, dh)
                        else:
                            if rad > 0:
                                rr(cc, (-sz.w) / 2, (-sz.h) / 2, sz.w, sz.h, rad)
                                cc.clip()
                            cc.drawImage(e, (-sz.w) / 2, (-sz.h) / 2, sz.w, sz.h)
                        cc.restore()
                    else:
                        cc.fillStyle = "#0b2330"
                        cc.fillRect((-sz.w) / 2, (-sz.h) / 2, sz.w, sz.h)
            const paint = _cbi7m5_24
            const fxl = V.fxActive(clip) if V.fxActive else []
            if fxl.length:
                V.fxDraw(c, clip, st, sz, paint, fxl)
            else:
                paint(c)
            c.restore()
    if (P.watermark and P.watermark.on) and (not o.noWM):
        V.drawWatermark(c, P)
V.drawFrame = _cbi7m5_23
# the camera: the whole frame is drawn once, then placed (moved, zoomed, turned, filtered) onto the real canvas
rawFrame = V.drawFrame
camTmp = None
V.camPreview = True
@arrow
def _cbi7m5_25(c, T, o):
    o = o or {}
    live = (V.camPreview != False) or V.exporting
    lay = V.camLayersAt(T) if (live and V.camLayersAt) else []
    st = (V.camAt(T) or ({"x": 0, "y": 0, "z": 1, "r": 0, "b": 1, "c": 1, "s": 1, "bl": 0, "h": 0} if lay.length else None)) if live else None
    if not st:
        return rawFrame(c, T, o)
    P = V.proj
    if not camTmp:
        camTmp = document.createElement("canvas")
    big = Math.max(P.w, P.h)
    M = 0 if lay.length else Math.min(big, Math.ceil((((Math.max(Math.abs(st.x), Math.abs(st.y)) / Math.min(1, st.z)) if (st.x or st.y) else 0) + (((big * ((1 / st.z) - 1)) / 2) if (st.z < 1) else 0)) + ((big * 0.5) if st.r else 0)))
    if (camTmp.width != (P.w + (2 * M))) or (camTmp.height != (P.h + (2 * M))):
        camTmp.width = P.w + (2 * M)
        camTmp.height = P.h + (2 * M)
    V._ox = V._oy = M
    try:
        rawFrame(camTmp.getContext("2d"), T, Object.assign({}, o, {"noWM": True}))
    finally:
        V._ox = V._oy = 0
    c.setTransform(1, 0, 0, 1, 0, 0)
    c.globalAlpha = 1
    c.globalCompositeOperation = "source-over"
    c.filter = "none"
    c.fillStyle = P.bg
    c.fillRect(0, 0, P.w, P.h)
    f = []
    if st.b != 1:
        f.push(("brightness(" + st.b) + ")")
    if st.c != 1:
        f.push(("contrast(" + st.c) + ")")
    if st.s != 1:
        f.push(("saturate(" + st.s) + ")")
    if st.h:
        f.push(("hue-rotate(" + st.h) + "deg)")
    if st.bl > 0:
        f.push(("blur(" + st.bl) + "px)")
    c.save()
    c.filter = f.join(" ") or "none"
    c.translate((P.w / 2) + st.x, (P.h / 2) + st.y)
    c.rotate((st.r * Math.PI) / 180)
    c.scale(st.z, st.z)
    c.translate((-P.w) / 2, (-P.h) / 2)
    c.drawImage(V.camFxRun(camTmp, T, lay) if lay.length else camTmp, -M, -M)
    c.restore()
    c.filter = "none"
    # the boxes of the clips follow the camera, so the handles in the editor sit on the picture
    ca = Math.cos((st.r * Math.PI) / 180)
    sa = Math.sin((st.r * Math.PI) / 180)
    @arrow
    def _cbi7m5_26(clip):
        b = clip._b
        if (((not b) or (b._cam == T)) or (T < clip.start)) or (T >= (clip.start + clip.dur)):
            return
        dx = (b.x - (P.w / 2)) * st.z
        dy = (b.y - (P.h / 2)) * st.z
        b.x = (((P.w / 2) + st.x) + (dx * ca)) - (dy * sa)
        b.y = (((P.h / 2) + st.y) + (dx * sa)) + (dy * ca)
        b.sc *= st.z
        b.rot += st.r
        b._cam = T
    P.clips.forEach(_cbi7m5_26)
    if (P.watermark and P.watermark.on) and (not o.noWM):
        V.drawWatermark(c, P)
V.drawFrame = _cbi7m5_25
# ---------- the optional Vida watermark: the Vida logo and its wordmark (Vi in cyan, da in orange) in a corner of the picture. Off unless the project turns it on (Canvas settings) ----------
wmImg = None
@arrow
def _cbi7m5_27():
    if not wmImg:
        wmImg = new Image()
        wmImg.src = new URL("favicon.svg", document.baseURI).href
    return wmImg if (wmImg.complete and (wmImg.naturalWidth > 0)) else None
wmLogo = _cbi7m5_27
wmLogo()
# start loading the logo now so it is ready the first time it is drawn
@arrow
def _cbi7m5_28(c, P):
    w = P.watermark
    show = w.show or "both"
    s = Math.max(8, (P.h * (w.size or 7)) / 100)
    m = Math.min(P.w, P.h) * 0.035
    fs = s * 0.82
    gap = s * 0.28
    logo = wmLogo() if (show != "word") else None
    c.save()
    c.setTransform(1, 0, 0, 1, 0, 0)
    c.filter = "none"
    c.globalCompositeOperation = "source-over"
    c.globalAlpha = clamp(0.85 if (w.opacity == None) else w.opacity, 0.05, 1)
    c.font = ("700 " + fs) + "px \"Space Grotesk\", Inter, system-ui, sans-serif"
    try:
        c.letterSpacing = ((-0.03) * fs) + "px"
    except Exception as e:
        # older browsers
        pass
    wVi = c.measureText("Vi").width
    wDa = c.measureText("da").width
    textW = (wVi + wDa) if (show != "logo") else 0
    logoW = s if (show != "word") else 0
    total = (logoW + (gap if (logoW and textW) else 0)) + textW
    pos = w.pos or "br"
    x0 = m if (pos[1] == "l") else ((P.w - m) - total)
    y0 = m if (pos[0] == "t") else ((P.h - m) - s)
    sh = w.shadow or {"on": True, "color": "#000000", "blur": 18, "dist": 5, "angle": 90, "opacity": 0.35}
    # shadow: how soft (% of the mark's height), how far, which way (90 = down), how strong
    if sh.on != False:
        const ang = ((90 if (sh.angle == None) else sh.angle) * Math.PI) / 180
        const d = (s * (5 if (sh.dist == None) else sh.dist)) / 100
        const hx = (sh.color or "#000000").replace("#", "")
        const n = parseInt(hx.replace(regex("(.)", "g"), "$1$1") if (hx.length == 3) else hx.padEnd(6, "0").slice(0, 6), 16)
        c.shadowColor = ((((((("rgba(" + ((n >> 16) & 255)) + ",") + ((n >> 8) & 255)) + ",") + (n & 255)) + ",") + clamp(0.35 if (sh.opacity == None) else sh.opacity, 0, 1)) + ")"
        c.shadowBlur = (s * (18 if (sh.blur == None) else sh.blur)) / 100
        c.shadowOffsetX = Math.cos(ang) * d
        c.shadowOffsetY = Math.sin(ang) * d
    x = x0
    if show != "word":
        if logo:
            c.drawImage(logo, x, y0, s, s)
        else:
            c.fillStyle = "#06b6d4"
            rr(c, x, y0, s, s, s * 0.22)
            c.fill()
        x += s + (gap if textW else 0)
    if show != "logo":
        c.textBaseline = "alphabetic"
        c.fillStyle = "#06b6d4"
        c.fillText("Vi", x, y0 + (s * 0.78))
        c.fillStyle = "#f97316"
        c.fillText("da", x + wVi, y0 + (s * 0.78))
    c.restore()
V.drawWatermark = _cbi7m5_28
# ---------- keeping the hidden players in step with the playhead ----------
# While a video jumps to another spot it has no picture for a moment, which showed as a dark flash (most with freeze frames). So the frame
# on screen is copied just before every jump, and drawn until the new one has arrived
holds = {}
# clip id -> canvas; asset id -> the latest one, for a clip that has no frame of its own yet (just split off)
def jump(clip, e, t):
    if (((clip.type == "video") and (not e.seeking)) and (e.readyState >= 2)) and e.videoWidth:
        js(r"""const h = holds[clip.id] || (holds[clip.id] = document.createElement('canvas'));""")
        declare h
        if (h.width != e.videoWidth) or (h.height != e.videoHeight):
            h.width = e.videoWidth
            h.height = e.videoHeight
        h.getContext("2d").drawImage(e, 0, 0)
        holds[clip.asset] = h
    e.currentTime = t
# what to draw for a picture or video clip right now
def pictureOf(clip):
    e = V.mediaEl(clip)
    if (not e) or (clip.type != "video"):
        return e
    if (e.readyState >= 2) and (not e.seeking):
        return e
    return (holds[clip.id] or holds[clip.asset]) or e
@arrow
def _cbi7m5_29(T, playing):
    # a video that starts soon is loaded and waiting at its first frame, so a cut does not flash either
    @arrow
    def _cbi7m5_30(clip):
        if (clip.type != "video") or (not ((clip.start > T) and ((clip.start - T) < 2))):
            return
        e = V.mediaEl(clip)
        if (e and (not e.seeking)) and (Math.abs((e.currentTime or 0) - clip.in) > 0.02):
            e.currentTime = clip.in
    V.proj.clips.forEach(_cbi7m5_30)
    @arrow
    def _cbi7m5_31(clip):
        if (clip.type != "video") and (clip.type != "audio"):
            return
        on = ((T >= clip.start) and (T < (clip.start + clip.dur))) and (not (((clip.type == "video") and V.proj.tracks[clip.track]) and V.proj.tracks[clip.track].hidden))
        muted = V.proj.tracks[clip.track] and V.proj.tracks[clip.track].muted
        if clip.type == "audio":
            const t0 = T - clip.start
            const s0 = V.speedAt(clip, t0)
            const w0 = V.srcTime(clip, t0) if on else 0
            const vol0 = 0 if muted else (clamp(V.valueAt(clip, "vol", t0), 0, 2) * Math.min(clamp((T - clip.start) / clip.fadeIn, 0, 1) if (clip.fadeIn > 0) else 1, clamp(((clip.start + clip.dur) - T) / clip.fadeOut, 0, 1) if (clip.fadeOut > 0) else 1))
            if syncSound(clip, V.assets[clip.asset], on, playing, w0, vol0, s0, t0):
                const pe = els[clip.id]
                if pe and (not pe.paused):
                    pe.pause()
                return
        e = V.mediaEl(clip) if on else els[clip.id]
        if not e:
            return
        if V.actx and (not gains[clip.id]):
            wire(clip, e)
        if not on:
            if not e.paused:
                e.pause()
            return
        tl = T - clip.start
        want = V.srcTime(clip, tl)
        g = gains[clip.id]
        sp = V.speedAt(clip, tl)
        vol = 0 if muted else (clamp(V.valueAt(clip, "vol", tl), 0, 2) * Math.min(clamp((T - clip.start) / clip.fadeIn, 0, 1) if (clip.fadeIn > 0) else 1, clamp(((clip.start + clip.dur) - T) / clip.fadeOut, 0, 1) if (clip.fadeOut > 0) else 1))
        if g:
            g.gain.value = vol
            chain(clip, g)
            setFilter(clip, tl)
        else:
            e.volume = clamp(vol, 0, 1)
        if sp < 0.0625:
            # frozen (or too slow for the browser to play): hold the player and move it to the right frame by hand, without sound
            if g:
                g.gain.value = 0
            else:
                e.volume = 0
            if not e.paused:
                e.pause()
            if (Math.abs((e.currentTime or 0) - want) > 0.02) and (not e.seeking):
                jump(clip, e, want)
            return
        if Math.abs(e.playbackRate - sp) > 0.005:
            e.playbackRate = sp
        if playing:
            if Math.abs((e.currentTime or 0) - want) > 0.25:
                jump(clip, e, want)
            if e.paused:
                @arrow
                def _cbi7m5_32():
                    pass
                e.play().catch(_cbi7m5_32)
        else:
            if not e.paused:
                e.pause()
            if (Math.abs((e.currentTime or 0) - want) > 0.02) and (not e.seeking):
                jump(clip, e, want)
    V.proj.clips.forEach(_cbi7m5_31)
V.syncMedia = _cbi7m5_29
