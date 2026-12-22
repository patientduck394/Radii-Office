# radix: js wrap
# Vida games, part 1: a tiny kit the break games share. GameKit.run({...}) opens a full-screen overlay with a sharp canvas (a 960 x 540 drawing space scaled to the real screen pixels),
# captures the keyboard so editor shortcuts do not fire, keeps a title screen and a game-over screen, and runs the loop. A game only says what it starts, updates, draws and does with input.
js("'use strict'")
W = 960
H = 540
rnd = lambda a, b: a + (Math.random() * (b - a))
clamp = lambda v, a, b: Math.max(a, Math.min(b, v))
audio = None
muted = False
def tone(f, d, type, v):
    if muted:
        return
    try:
        const A = window.AudioContext or window.webkitAudioContext
        audio = audio or new A()
        const o = audio.createOscillator()
        const g = audio.createGain()
        o.type = type or "sine"
        o.frequency.value = f
        g.gain.value = v or 0.07
        o.connect(g)
        g.connect(audio.destination)
        o.start()
        g.gain.exponentialRampToValueAtTime(0.0001, audio.currentTime + d)
        o.stop(audio.currentTime + d)
    except Exception as e:
        pass
font = lambda w, s: ((w + " ") + s) + "px \"Space Grotesk\", Inter, system-ui, sans-serif"
@arrow
def _cbqspz_1(k):
    try:
        return (+localStorage.getItem(k)) or 0
    except Exception as e:
        return 0
@arrow
def _cbqspz_2(k, v):
    try:
        localStorage.setItem(k, v)
    except Exception as e:
        pass
best = {"get": _cbqspz_1, "set": _cbqspz_2}
def run(def_):
    g = {"W": W, "H": H, "def": def_, "mode": "title", "t": 0, "keys": {}, "mouse": None, "parts": [], "K": 1, "result": "", "best": best.get(def_.bestKey) if def_.bestKey else 0, "S": {}, "shake": 0, "msg": "", "msgT": 0}
    root = document.createElement("div")
    root.className = "gameov"
    root.innerHTML = ((("<div class=\"vwrap\"><canvas class=\"gcv\"></canvas><button class=\"ib vclose\" title=\"Back to the games (Esc)\" aria-label=\"Back\">" + window.Vida.icon("x")) + "</button><button class=\"ib vmute\" title=\"Sound on or off (M)\" aria-label=\"Sound\">") + window.Vida.icon("vol")) + "</button></div>"
    document.body.appendChild(root)
    cv = root.querySelector(".gcv")
    c = cv.getContext("2d")
    g.cv = cv
    g.c = c
    g.root = root
    raf = 0
    last = performance.now()
    open = True
    ro = None
    g.tone = tone
    g.font = font
    g.rnd = rnd
    g.clamp = clamp
    g.store = best
    @arrow
    def _cbqspz_3(x, y, w, h, r):
        c.beginPath()
        c.moveTo(x + r, y)
        c.arcTo(x + w, y, x + w, y + h, r)
        c.arcTo(x + w, y + h, x, y + h, r)
        c.arcTo(x, y + h, x, y, r)
        c.arcTo(x, y, x + w, y, r)
        c.closePath()
    g.rr = _cbqspz_3
    @arrow
    def _cbqspz_4(x, y, n, cols, sp):
        cfor let i = 0; i < n; i += 1:
            const a = rnd(0, Math.PI * 2)
            const v = rnd(40, sp or 260)
            g.parts.push({"x": x, "y": y, "vx": Math.cos(a) * v, "vy": ((Math.sin(a) * v) * 0.8) - rnd(30, 150), "life": rnd(0.5, 1), "c": cols[i % cols.length], "r": rnd(2.2, 5.5)})
    g.burst = _cbqspz_4
    @arrow
    def _cbqspz_5(t, s):
        g.msg = t
        g.msgT = s or 1.2
    g.say = _cbqspz_5
    @arrow
    def _cbqspz_6(text):
        g.mode = "over"
        g.result = text
        if def_.bestKey and (g.score > g.best):
            g.best = g.score
            best.set(def_.bestKey, g.best)
            g.newBest = True
        else:
            g.newBest = False
    g.over = _cbqspz_6
    @arrow
    def _cbqspz_7():
        g.mode = "play"
        g.parts = []
        g.msgT = 0
        g.newBest = False
        g.keys = {}
        g.score = 0
        def_.start(g)
    g.start = _cbqspz_7
    @arrow
    def _cbqspz_8():
        if not open:
            return
        open = False
        cancelAnimationFrame(raf)
        document.removeEventListener("keydown", onKey, True)
        document.removeEventListener("keyup", onKey, True)
        window.removeEventListener("resize", resize)
        if ro:
            ro.disconnect()
        root.remove()
        if window.VidaBg:
            VidaBg.paused = False
        if def_.onClose:
            def_.onClose()
    g.close = _cbqspz_8
    def resize():
        r = cv.getBoundingClientRect()
        dpr = Math.min(3, window.devicePixelRatio or 1)
        w = Math.max(320, Math.round(r.width * dpr))
        if cv.width != w:
            cv.width = w
            cv.height = Math.round((w * 9) / 16)
        g.K = cv.width / W
    def pos(e):
        r = cv.getBoundingClientRect()
        p = e.touches[0] if e.touches else e
        return {"x": ((p.clientX - r.left) / r.width) * W, "y": ((p.clientY - r.top) / r.height) * H}
    btn = {"x": (W / 2) - 120, "y": 330, "w": 240, "h": 58}
    def onKey(e):
        if not open:
            return
        e.stopImmediatePropagation()
        k = e.key.toLowerCase() if (e.key.length == 1) else e.key
        down = e.type == "keydown"
        if down:
            if k == "Escape":
                g.close()
                return
            if (k == "m") and (not def_.typing):
                muted = not muted
                root.querySelector(".vmute").innerHTML = window.Vida.icon("mute" if muted else "vol")
            if g.mode != "play":
                if (k == " ") or (k == "Enter"):
                    g.start()
                    e.preventDefault()
                return
            if (k == " ") or k.startsWith("Arrow"):
                e.preventDefault()
            if not g.keys[k]:
                g.keys[k] = True
                if def_.key:
                    def_.key(g, k, True)
        else:
            g.keys[k] = False
            if def_.key and (g.mode == "play"):
                def_.key(g, k, False)
    root.querySelector(".vclose").onclick = g.close
    @arrow
    def _cbqspz_9():
        muted = not muted
        root.querySelector(".vmute").innerHTML = window.Vida.icon("mute" if muted else "vol")
    root.querySelector(".vmute").onclick = _cbqspz_9
    @arrow
    def _cbqspz_10(e):
        if e.target == root:
            g.close()
    root.addEventListener("pointerdown", _cbqspz_10)
    @arrow
    def _cbqspz_11(e):
        g.mouse = pos(e)
        if (g.mode == "play") and def_.move:
            def_.move(g, g.mouse)
    cv.addEventListener("pointermove", _cbqspz_11)
    @arrow
    def _cbqspz_12(e):
        p = pos(e)
        g.mouse = p
        if g.mode != "play":
            if (((p.x > btn.x) and (p.x < (btn.x + btn.w))) and (p.y > btn.y)) and (p.y < (btn.y + btn.h)):
                g.start()
            return
        if def_.down:
            def_.down(g, p, e)
    cv.addEventListener("pointerdown", _cbqspz_12)
    cv.addEventListener("contextmenu", lambda e: e.preventDefault())
    @arrow
    def _cbqspz_13(e):
        if (g.mode == "play") and def_.up:
            def_.up(g, pos(e))
    cv.addEventListener("pointerup", _cbqspz_13)
    document.addEventListener("keydown", onKey, True)
    document.addEventListener("keyup", onKey, True)
    window.addEventListener("resize", resize)
    if window.ResizeObserver:
        ro = new ResizeObserver(resize)
        ro.observe(cv)
    resize()
    if window.VidaBg:
        VidaBg.paused = True
    def overlay():
        c.fillStyle = "rgba(255,255,255,.82)"
        c.fillRect(0, 0, W, H)
        c.textAlign = "left"
        c.font = font(700, 58)
        a = def_.title[0] + " "
        b = def_.title[1]
        wa = c.measureText(a).width
        wb = c.measureText(b).width
        x0 = (W / 2) - ((wa + wb) / 2)
        c.fillStyle = "#06b6d4"
        c.fillText(a, x0, 172)
        c.fillStyle = "#f97316"
        c.fillText(b, x0 + wa, 172)
        c.textAlign = "center"
        if g.mode == "over":
            c.font = font(700, 27)
            c.fillStyle = "#0c2f3f"
            c.fillText(g.result + ("  (a new best!)" if g.newBest else ""), W / 2, 232)
        else:
            c.font = "500 18px Inter, system-ui, sans-serif"
            c.fillStyle = "#334155"
            c.fillText(def_.sub, W / 2, 232)
        c.font = "500 17px Inter, system-ui, sans-serif"
        c.fillStyle = "#475569"
        (def_.help or []).forEach(lambda l, i: c.fillText(l, W / 2, 268 + (i * 24)))
        gr = c.createLinearGradient(btn.x, btn.y, btn.x + btn.w, btn.y)
        gr.addColorStop(0, "#f97316")
        gr.addColorStop(1, "#ea580c")
        c.fillStyle = gr
        g.rr(btn.x, btn.y, btn.w, btn.h, 18)
        c.fill()
        c.fillStyle = "#fff"
        c.font = font(700, 22)
        c.fillText("Play again" if (g.mode == "over") else "Play", W / 2, btn.y + 37)
        c.fillStyle = "#64748b"
        c.font = "600 15px Inter, system-ui, sans-serif"
        c.fillText(("Best: " + g.best) + (def_.unit or ""), W / 2, 424)
        c.fillText("Esc goes back to the games", W / 2, 450)
    def loop(now):
        raf = requestAnimationFrame(loop)
        dt = Math.min(0.033, ((now - last) / 1000) or 0.016)
        last = now
        g.t += dt
        g.msgT = Math.max(0, g.msgT - dt)
        g.shake = Math.max(0, g.shake - dt)
        if g.mode == "play":
            def_.update(g, dt)
        cfor let i = g.parts.length - 1; i >= 0; i -= 1:
            const p = g.parts[i]
            p.life -= dt
            p.vy += 500 * dt
            p.x += p.vx * dt
            p.y += p.vy * dt
            if p.life <= 0:
                g.parts.splice(i, 1)
        c.setTransform(g.K, 0, 0, g.K, 0, 0)
        c.clearRect(0, 0, W, H)
        c.save()
        if g.shake > 0:
            c.translate(rnd(-2.5, 2.5), rnd(-2.5, 2.5))
        def_.draw(g)
        @arrow
        def _cbqspz_14(p):
            c.globalAlpha = clamp(p.life * 2, 0, 1)
            c.fillStyle = p.c
            c.beginPath()
            c.arc(p.x, p.y, p.r, 0, 7)
            c.fill()
        g.parts.forEach(_cbqspz_14)
        c.globalAlpha = 1
        c.restore()
        if (g.msgT > 0) and (g.mode == "play"):
            c.globalAlpha = clamp(g.msgT * 2, 0, 1)
            c.textAlign = "center"
            c.font = font(700, 30)
            c.fillStyle = "#fff"
            c.strokeStyle = "#0891b2"
            c.lineWidth = 7
            c.lineJoin = "round"
            c.strokeText(g.msg, W / 2, 150)
            c.fillText(g.msg, W / 2, 150)
            c.globalAlpha = 1
        if g.mode != "play":
            overlay()
    if def_.init:
        def_.init(g)
    raf = requestAnimationFrame(loop)
    return g
window.GameKit = {"run": run, "W": W, "H": H, "rnd": rnd, "clamp": clamp, "font": font, "best": best, "tone": tone}
