# radix: js wrap
# Vida games, part 4: Lap Splash, a swimming race seen from above. Four lanes, three rivals. Swim by tapping Left and Right (or A and D, or click) in rhythm: each stroke pushes you forward and the water slows you down
# again. Change lanes with Up and Down (or the mouse) to dodge floaties and pick up the orange speed rings. First to the wall wins.
js("'use strict'")
TRACK = 5200
LANES = 4
LY = lambda i: 150 + (i * 100)
TOPY = 100
BOTY = 500
rr = lambda n, a, b: Math.max(a, Math.min(b, n))
rnd = lambda a, b: a + (Math.random() * (b - a))
CAPS = ["#22d3ee", "#f97316", "#ffffff", "#5eead4"]
def build():
    obs = []
    toks = []
    x = 780
    while x < (TRACK - 420):
        const free = Math.floor(Math.random() * LANES)
        const n = 1 if (Math.random() < 0.55) else 2
        const used = []
        cfor let k = 0; k < n; k += 1:
            let ln
            do:
                ln = Math.floor(Math.random() * LANES)
            while (ln == free) or used.includes(ln)
            used.push(ln)
            obs.push({"x": x + rnd(-20, 20), "lane": ln, "type": "ring" if (Math.random() < 0.6) else "ball", "hit": 0})
        if Math.random() < 0.7:
            toks.push({"x": x + rnd(90, 150), "lane": free, "taken": False})
        x += rnd(190, 280)
    return {"obs": obs, "toks": toks}
@arrow
def _cbclwb_16(onClose):
    def _cbclwb_17(g):
        w = build()
        g.S = {"obs": w.obs, "toks": w.toks, "t": 0, "cd": 3.4, "tokens": 0, "done": False, "finishT": 0, "order": [], "useMouse": False, "side": 0, "lastTap": -9, "sw": [{"me": True, "x": 0, "y": LY(1), "lane": 1, "v": 0, "cap": CAPS[0], "ph": 0, "fin": 0}, *[0, 2, 3].map(lambda ln, i: {"me": False, "x": 0, "y": LY(ln), "lane": ln, "v": 0, "cap": CAPS[i + 1], "ph": Math.random() * 6, "fin": 0, "base": (285 + (i * 14)) + rnd(-10, 10), "burst": Math.random() * 6})]}
    def _cbclwb_18(g, k, down):
        S = g.S
        if (not down) or (S.cd > 0):
            return
        me = S.sw[0]
        if (k == "ArrowUp") or (k == "w"):
            me.lane = rr(me.lane - 1, 0, 3)
            S.useMouse = False
        elif (k == "ArrowDown") or (k == "s"):
            me.lane = rr(me.lane + 1, 0, 3)
            S.useMouse = False
        elif (k == "ArrowLeft") or (k == "a"):
            stroke(g, -1)
        elif (k == "ArrowRight") or (k == "d"):
            stroke(g, 1)
    def _cbclwb_19(g):
        S = g.S
        if S.cd > 0:
            return
        stroke(g, (-S.side) or 1)
    def _cbclwb_20(g, p):
        S = g.S
        if not S:
            return
        S.useMouse = True
        S.mouseLane = rr(Math.floor((p.y - TOPY) / 100), 0, 3)
    def _cbclwb_21(g, dt):
        S = g.S
        me = S.sw[0]
        if S.cd > 0:
            const before = Math.ceil(S.cd)
            S.cd -= dt
            if (Math.ceil(S.cd) != before) and (S.cd > 0):
                g.tone(520, 0.12, "triangle", 0.06)
            if S.cd <= 0:
                g.say("GO!", 0.8)
                g.tone(880, 0.3, "sine", 0.08)
        elif not S.done:
            S.t += dt
        if S.useMouse and (S.mouseLane != None):
            me.lane = S.mouseLane
        @arrow
        def _cbclwb_22(s, i):
            if s.fin:
                s.v *= Math.pow(0.4, dt)
                s.x += s.v * dt
                return
            if (not s.me) and (S.cd <= 0):
                s.burst -= dt
                const tgt = (s.base + (Math.sin((S.t * 0.9) + (i * 2)) * 36)) + (50 if (s.burst < 0) else 0)
                if s.burst < (-0.7):
                    s.burst = rnd(2, 5)
                s.v += (tgt - s.v) * Math.min(1, dt * 2.4)
                const near = S.obs.find(lambda o: ((o.lane == s.lane) and ((o.x - s.x) > 30)) and ((o.x - s.x) < 200))
                if near and (Math.random() < (dt * 3)):
                    const opts = [s.lane - 1, s.lane + 1].filter(lambda l: ((l >= 0) and (l < LANES)) and (not S.obs.some(lambda o: (o.lane == l) and (Math.abs(o.x - near.x) < 120))))
                    if opts.length:
                        s.lane = opts[Math.floor(Math.random() * opts.length)]
            s.y += (LY(s.lane) - s.y) * Math.min(1, dt * 9)
            if s.me:
                s.v *= Math.exp((-1.75) * dt)
            s.v = rr(s.v, 0, 470)
            s.x += s.v * dt
            s.ph += (s.v * dt) * 0.045
            @arrow
            def _cbclwb_23(o):
                if (((o.lane == s.lane) and (Math.abs(o.x - s.x) < 40)) and (Math.abs(s.y - LY(o.lane)) < 40)) and (not (o.hitBy and o.hitBy.includes(s))):
                    js(r"""(o.hitBy = o.hitBy || []).push(s);""")
                    s.v *= 0.3
                    o.hit = 0.4
                    if s.me:
                        g.shake = 0.2
                        g.tone(170, 0.25, "sawtooth", 0.05)
                        g.say("Splash! Slowed down", 0.8)
            S.obs.forEach(_cbclwb_23)
            if s.me:
                @arrow
                def _cbclwb_24(tk):
                    if ((not tk.taken) and (tk.lane == s.lane)) and (Math.abs(tk.x - s.x) < 34):
                        tk.taken = True
                        s.v = Math.min(470, s.v + 120)
                        S.tokens += 1
                        g.tone(900, 0.12, "sine", 0.07)
                        g.burst(640, s.y, 12, ["#f97316", "#fff"], 220)
                S.toks.forEach(_cbclwb_24)
            if (s.x >= TRACK) and (not s.fin):
                s.fin = S.t
                S.order.push(s)
                if s.me:
                    const place = S.order.length
                    const pts = Math.max(0, Math.round(((1200 - (S.t * 45)) + (S.tokens * 20)) + ((4 - place) * 120)))
                    g.score = pts
                    S.done = True
                    @arrow
                    def _cbclwb_25():
                        if g.mode == "play":
                            g.over(((((["1st", "2nd", "3rd", "4th"][place - 1] + " place in ") + S.t.toFixed(1)) + "s  ·  ") + pts) + " points")
                    setTimeout(_cbclwb_25, 900)
        S.sw.forEach(_cbclwb_22)
        @arrow
        def _cbclwb_26(o):
            o.hit = Math.max(0, o.hit - dt)
        S.obs.forEach(_cbclwb_26)
    def _cbclwb_27(g):
        c = g.c
        S = g.S
        W = g.W
        H = g.H
        tm = g.t
        if not S.sw:
            S.sw = [{"me": True, "x": 0, "y": LY(1), "lane": 1, "v": 0, "cap": CAPS[0], "ph": 0, "fin": 0}]
            S.obs = []
            S.toks = []
            S.cd = 0
            S.t = 0
            S.tokens = 0
            S.order = []
        me = S.sw[0]
        cx = rr(me.x - 250, 0, (TRACK - W) + 160)
        c.fillStyle = "#ffffff"
        c.fillRect(0, 0, W, H)
        c.fillStyle = "rgba(6,182,212,.12)"
        cfor let x = 20; x < W; x += 34:
            cfor let y = 14; y < 84; y += 34:
                c.beginPath()
                c.arc(x, y, 2, 0, 7)
                c.fill()
        wg = c.createLinearGradient(0, TOPY, 0, BOTY)
        wg.addColorStop(0, "#4be0f4")
        wg.addColorStop(1, "#0fb4d4")
        c.fillStyle = wg
        c.fillRect(0, TOPY, W, BOTY - TOPY)
        c.save()
        c.beginPath()
        c.rect(0, TOPY, W, BOTY - TOPY)
        c.clip()
        c.strokeStyle = "rgba(255,255,255,.2)"
        c.lineWidth = 2
        cfor let k = 0; k < 6; k += 1:
            c.beginPath()
            cfor let i = 0; i <= W; i += 14:
                const yy = ((TOPY + 30) + (k * 70)) + (Math.sin(((tm * 1.4) + ((i + cx) * 0.03)) + (k * 1.7)) * 6)
                c.lineTo(i, yy) if i else c.moveTo(i, yy)
            c.stroke()
        c.strokeStyle = "rgba(8,80,110,.25)"
        c.lineWidth = 6
        cfor let i = 0; i < LANES; i += 1:
            const y = LY(i)
            cfor let x = -(cx % 160); x < W; x += 160:
                c.beginPath()
                c.moveTo(x, y)
                c.lineTo(x + 70, y)
                c.stroke()
        cfor let i = 0; i <= LANES; i += 1:
            const y = TOPY + (i * 100)
            cfor let x = -(cx % 14); x < W; x += 14:
                c.fillStyle = "#f97316" if ((Math.floor((x + cx) / 14) % 3) == 0) else "#ffffff"
                c.beginPath()
                c.arc(x, y, 5 if ((i == 0) or (i == LANES)) else 4, 0, 7)
                c.fill()
        if cx < 80:
            c.fillStyle = "#ffffff"
            c.fillRect(0, TOPY, 70 - cx, BOTY - TOPY)
        fx = TRACK - cx
        if fx < (W + 60):
            cfor let k = 0; k < 20; k += 1:
                c.fillStyle = "#0c2f3f" if (k % 2) else "#ffffff"
                c.fillRect(fx, TOPY + (k * 20), 14, 20)
                c.fillStyle = "#ffffff" if (k % 2) else "#0c2f3f"
                c.fillRect(fx + 14, TOPY + (k * 20), 14, 20)
            c.fillStyle = "#fff"
            c.fillRect(fx + 28, TOPY, W, BOTY - TOPY)
        @arrow
        def _cbclwb_28(tk):
            if tk.taken:
                return
            const x = tk.x - cx
            const y = LY(tk.lane)
            if (x < (-40)) or (x > (W + 40)):
                return
            c.strokeStyle = "#f97316"
            c.lineWidth = 7
            c.beginPath()
            c.arc(x, y, 15 + (Math.sin((tm * 6) + tk.x) * 1.5), 0, 7)
            c.stroke()
            c.strokeStyle = "#fff"
            c.lineWidth = 2.5
            c.beginPath()
            c.arc(x, y, 15, 0.3, 1.8)
            c.stroke()
        S.toks.forEach(_cbclwb_28)
        @arrow
        def _cbclwb_29(o):
            const x = o.x - cx
            const y = LY(o.lane) + (Math.sin((tm * 2) + o.x) * 3)
            if (x < (-60)) or (x > (W + 60)):
                return
            c.fillStyle = "rgba(8,80,110,.25)"
            c.beginPath()
            c.ellipse(x + 4, y + 6, 30, 26, 0, 0, 7)
            c.fill()
            if o.type == "ring":
                cfor let k = 0; k < 8; k += 1:
                    c.fillStyle = "#fff" if (k % 2) else "#f97316"
                    c.beginPath()
                    c.moveTo(x, y)
                    c.arc(x, y, 28 + (o.hit * 8), (k * Math.PI) / 4, ((k + 1) * Math.PI) / 4)
                    c.closePath()
                    c.fill()
                c.fillStyle = "#17b8d8"
                c.beginPath()
                c.arc(x, y, 14, 0, 7)
                c.fill()
            else:
                c.save()
                c.translate(x, y)
                c.rotate(o.x)
                c.beginPath()
                c.arc(0, 0, 24 + (o.hit * 8), 0, 7)
                c.clip()
                c.fillStyle = "#fff"
                c.fillRect(-30, -30, 60, 60)
                c.strokeStyle = "#22d3ee"
                c.lineWidth = 8
                c.beginPath()
                c.arc(-26, 0, 26, -1.1, 1.1)
                c.stroke()
                c.strokeStyle = "#f97316"
                c.beginPath()
                c.arc(26, 0, 26, Math.PI - 1.1, Math.PI + 1.1)
                c.stroke()
                c.restore()
        S.obs.forEach(_cbclwb_29)
        @arrow
        def _cbclwb_30(s):
            const x = s.x - cx
            const y = s.y
            if (x < (-80)) or (x > (W + 80)):
                return
            sw = Math.sin(s.ph * 3.2) * 0.9
            c.save()
            c.translate(x, y)
            c.fillStyle = "rgba(8,80,110,.25)"
            c.beginPath()
            c.ellipse(4, 6, 38, 15, 0, 0, 7)
            c.fill()
            c.strokeStyle = "#ffd7b8"
            c.lineWidth = 7
            c.lineCap = "round"
            c.beginPath()
            c.moveTo(14, -8)
            c.lineTo(14 + (22 * Math.cos(sw)), ((-8) - (16 * Math.sin(sw))) - 8)
            c.moveTo(14, 8)
            c.lineTo(14 + (22 * Math.cos(-sw)), (8 + (16 * Math.sin(-sw))) + 8)
            c.stroke()
            c.fillStyle = "#0891b2" if s.me else "#334155"
            g.rr(-32, -10, 50, 20, 10)
            c.fill()
            c.fillStyle = s.cap
            c.beginPath()
            c.arc(24, 0, 12, 0, 7)
            c.fill()
            c.strokeStyle = "rgba(8,80,110,.4)"
            c.lineWidth = 2
            c.stroke()
            c.fillStyle = "rgba(255,255,255,.55)"
            c.beginPath()
            c.ellipse(21, -4, 5, 3, 0, 0, 7)
            c.fill()
            c.fillStyle = "rgba(255,255,255,.7)"
            cfor let k = 0; k < 3; k += 1:
                c.beginPath()
                c.arc(((-40) - (k * 11)) - ((s.ph * 7) % 9), Math.sin(s.ph + k) * 4, 3 - (k * 0.6), 0, 7)
                c.fill()
            if s.me:
                c.fillStyle = "#f97316"
                c.beginPath()
                c.moveTo(-6, -22)
                c.lineTo(6, -22)
                c.lineTo(0, -14)
                c.closePath()
                c.fill()
            c.restore()
        S.sw.slice().sort(lambda a, b: a.y - b.y).forEach(_cbclwb_30)
        c.restore()
        c.fillStyle = "#fff"
        c.fillRect(0, BOTY + 4, W, H - BOTY)
        c.fillStyle = "rgba(15,23,42,.12)"
        g.rr(40, 36, W - 80, 10, 5)
        c.fill()
        @arrow
        def _cbclwb_31(s):
            c.fillStyle = s.cap
            c.strokeStyle = "#0891b2"
            c.lineWidth = 2
            c.beginPath()
            c.arc(40 + ((W - 80) * Math.min(1, s.x / TRACK)), 41, 9 if s.me else 7, 0, 7)
            c.fill()
            c.stroke()
        S.sw.forEach(_cbclwb_31)
        c.textAlign = "left"
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 14)
        c.fillText("TIME", 40, 78)
        c.font = g.font(700, 26)
        c.fillText((S.t or 0).toFixed(1) + "s", 92, 80)
        c.textAlign = "center"
        c.fillStyle = "#0891b2"
        c.font = g.font(700, 13)
        c.fillText("SPEED", (W / 2) - 80, 78)
        c.fillStyle = "rgba(15,23,42,.12)"
        g.rr((W / 2) - 40, 66, 160, 12, 6)
        c.fill()
        sp = rr(me.v / 470, 0, 1)
        c.fillStyle = "#f97316" if (sp > 0.7) else "#22d3ee"
        g.rr((W / 2) - 40, 66, Math.max(10, 160 * sp), 12, 6)
        c.fill()
        c.textAlign = "right"
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 14)
        c.fillText("RINGS " + (S.tokens or 0), W - 40, 78)
        c.textAlign = "center"
        c.fillStyle = "#64748b"
        c.font = "600 14px Inter, system-ui, sans-serif"
        c.fillText("Tap Left and Right in rhythm  ·  Up and Down change lanes", W / 2, H - 14)
        if S.cd > 0:
            c.fillStyle = "#ffffff"
            c.strokeStyle = "#0891b2"
            c.lineWidth = 9
            c.lineJoin = "round"
            c.font = g.font(700, 96)
            const n = String(Math.ceil(S.cd))
            c.strokeText("Ready" if (S.cd > 3) else n, W / 2, 330)
            c.fillText("Ready" if (S.cd > 3) else n, W / 2, 330)
    return window.GameKit.run({"title": ["Lap", "Splash"], "sub": "Swim to the wall before your rivals!", "bestKey": "vida_swim_best", "unit": " points", "onClose": onClose, "help": ["Tap Left and Right (or A and D, or click) in rhythm to swim", "Up and Down (or the mouse) change lanes  ·  dodge floaties, grab the orange rings"], "start": _cbclwb_17, "key": _cbclwb_18, "down": _cbclwb_19, "move": _cbclwb_20, "update": _cbclwb_21, "draw": _cbclwb_27})
window.GameKit.swim = _cbclwb_16
def stroke(g, side):
    S = g.S
    me = S.sw[0]
    if (S.cd > 0) or me.fin:
        return
    now = S.t
    gap = now - S.lastTap
    alt = side != S.side
    imp = 118 if alt else 34
    if (alt and (gap > 0.14)) and (gap < 0.36):
        imp *= 1.22
    me.v += imp
    me.ph += 0.9
    S.side = side
    S.lastTap = now
    g.tone(300 + (60 if alt else 0), 0.06, "triangle", 0.03)
