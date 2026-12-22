# radix: js wrap
# Vida games, part 8: Duck Pop (whack the ducks, spare the urchins) and Slide Runner (race down a water slide, dodge and grab rings).
js("'use strict'")
W = 960
H = 540
rnd = lambda a, b: a + (Math.random() * (b - a))
clamp = lambda v, a, b: Math.max(a, Math.min(b, v))
TAU = Math.PI * 2
def clock(g, s, x, y):
    c = g.c
    c.textAlign = "left"
    c.fillStyle = "#0c2f3f"
    c.font = g.font(700, 14)
    c.fillText("TIME", x, y)
    c.font = g.font(700, 32)
    c.fillStyle = "#f97316" if (s < 10) else "#0c2f3f"
    c.fillText(Math.max(0, Math.ceil(s)) + "s", x, y + 34)
def bgDots(g, y1, y2, tint):
    c = g.c
    c.fillStyle = tint or "rgba(6,182,212,.13)"
    cfor let x = 20; x < W; x += 34:
        cfor let y = y1; y < y2; y += 34:
            c.beginPath()
            c.arc(x, y, 2, 0, 7)
            c.fill()
# ================= Duck Pop =================
HOLES = []
cfor let r = 0; r < 3; r += 1:
    cfor let q = 0; q < 3; q += 1:
        HOLES.push({"x": 300 + (q * 180), "y": 200 + (r * 120), "up": 0, "kind": "", "life": 0, "wait": rnd(0.2, 1.5), "hit": 0})
KEYS9 = ["q", "w", "e", "a", "s", "d", "z", "x", "c"]
def whack(g, i):
    S = g.S
    h = S.holes[i]
    if ((not h) or (h.up < 0.45)) or (h.hit > 0):
        return
    h.hit = 0.4
    h.life = 0
    h.popped = True
    if h.kind == "urchin":
        S.time = Math.max(0, S.time - 4)
        g.score = Math.max(0, g.score - 3)
        g.shake = 0.25
        g.say("Ouch! -4 seconds", 0.8)
        g.tone(150, 0.3, "sawtooth", 0.06)
        g.burst(h.x, h.y, 14, ["#475569", "#94a3b8"], 240)
    else:
        const pts = 5 if (h.kind == "gold") else 1
        g.score += pts
        S.combo += 1
        g.tone(900 if (h.kind == "gold") else (620 + (Math.min(8, S.combo) * 30)), 0.1, "triangle", 0.06)
        g.burst(h.x, h.y - 20, 18 if (h.kind == "gold") else 8, ["#f97316", "#fff"] if (h.kind == "gold") else ["#22d3ee", "#fff"], 240)
@arrow
def _cb8oep_9(onClose):
    def _cb8oep_10(g):
        g.S = {"time": 45, "combo": 0, "el": 0, "holes": HOLES.map(lambda h: Object.assign({}, h, {"up": 0, "kind": "", "life": 0, "wait": rnd(0.2, 1.5), "hit": 0}))}
    def _cb8oep_11(g, k, down):
        i = KEYS9.indexOf(k)
        if down and (i >= 0):
            whack(g, i)
    def _cb8oep_12(g, p):
        S = g.S
        best = -1
        bd = 70
        @arrow
        def _cb8oep_13(h, i):
            d = Math.hypot(p.x - h.x, p.y - (h.y - (26 * h.up)))
            if d < bd:
                bd = d
                best = i
        S.holes.forEach(_cb8oep_13)
        if best >= 0:
            whack(g, best)
    def _cb8oep_14(g, dt):
        S = g.S
        S.time -= dt
        S.el += dt
        if S.time <= 0:
            g.over(("Time is up! " + g.score) + " points")
            return
        speed = 1 + (S.el / 40)
        @arrow
        def _cb8oep_15(h):
            h.hit = Math.max(0, h.hit - dt)
            if not h.kind:
                h.wait -= dt
                h.up = Math.max(0, h.up - (dt * 6))
                if (h.wait <= 0) and (S.holes.filter(lambda q: q.kind).length < (2 + Math.floor(S.el / 15))):
                    const r = Math.random()
                    h.kind = "urchin" if (r < 0.14) else ("gold" if (r < 0.28) else "duck")
                    h.life = Math.max(0.6, rnd(1.1, 1.8) / speed)
                    h.up = 0
                elif h.wait <= 0:
                    h.wait = 0.2
                return
            if h.hit > 0:
                h.up = Math.max(0, h.up - (dt * 5))
            elif h.life > 0:
                h.up = Math.min(1, h.up + (dt * 7))
                h.life -= dt
            else:
                h.up -= dt * 6
            if ((h.up <= 0) and (h.life <= 0)) and (h.hit <= 0):
                if (not h.popped) and (h.kind != "urchin"):
                    S.combo = 0
                h.kind = ""
                h.up = 0
                h.popped = False
                h.wait = rnd(0.25, 1.1) / speed
        S.holes.forEach(_cb8oep_15)
    def _cb8oep_16(g):
        c = g.c
        S = g.S
        t = g.t
        if not S.holes:
            S.holes = HOLES.map(lambda h: Object.assign({}, h, {"up": 0, "kind": "", "life": 0, "hit": 0}))
            S.time = 45
            S.combo = 0
        sky = c.createLinearGradient(0, 0, 0, H)
        sky.addColorStop(0, "#ffffff")
        sky.addColorStop(1, "#d4f6fb")
        c.fillStyle = sky
        c.fillRect(0, 0, W, H)
        bgDots(g, 14, 120)
        wg = c.createLinearGradient(0, 140, 0, H)
        wg.addColorStop(0, "#4be0f4")
        wg.addColorStop(1, "#0fb4d4")
        c.fillStyle = wg
        g.rr(150, 130, 660, 400, 40)
        c.fill()
        c.strokeStyle = "rgba(255,255,255,.25)"
        c.lineWidth = 2
        cfor let k = 0; k < 6; k += 1:
            c.beginPath()
            cfor let x = 170; x <= 790; x += 14:
                const y = (160 + (k * 62)) + (Math.sin(((t * 1.5) + (x * 0.04)) + k) * 5)
                c.lineTo(x, y) if (x > 170) else c.moveTo(x, y)
            c.stroke()
        @arrow
        def _cb8oep_17(h, i):
            c.fillStyle = "rgba(8,80,110,.28)"
            c.beginPath()
            c.ellipse(h.x, h.y + 18, 62, 22, 0, 0, 7)
            c.fill()
            if h.kind and (h.up > 0):
                c.save()
                c.beginPath()
                c.rect(h.x - 80, h.y - 120, 160, 138)
                c.clip()
                const y = (h.y + 26) - (h.up * 62)
                c.translate(h.x, y)
                if h.kind == "urchin":
                    c.fillStyle = "#334155"
                    c.beginPath()
                    c.arc(0, 0, 26, 0, 7)
                    c.fill()
                    c.strokeStyle = "#475569"
                    c.lineWidth = 4
                    c.lineCap = "round"
                    cfor let k = 0; k < 14; k += 1:
                        const a = (k / 14) * TAU
                        c.beginPath()
                        c.moveTo(Math.cos(a) * 26, Math.sin(a) * 26)
                        c.lineTo(Math.cos(a) * 38, Math.sin(a) * 38)
                        c.stroke()
                    c.fillStyle = "#fff"
                    c.beginPath()
                    c.arc(-8, -3, 4, 0, 7)
                    c.arc(8, -3, 4, 0, 7)
                    c.fill()
                else:
                    const col = "#f97316" if (h.kind == "gold") else "#fcd34d"
                    c.fillStyle = col
                    c.beginPath()
                    c.ellipse(0, 12, 34, 26, 0, 0, 7)
                    c.fill()
                    c.beginPath()
                    c.arc(0, -16, 22, 0, 7)
                    c.fill()
                    c.fillStyle = "#fff" if (h.kind == "gold") else "#f97316"
                    c.beginPath()
                    c.moveTo(14, -14)
                    c.lineTo(34, -10)
                    c.lineTo(14, -4)
                    c.closePath()
                    c.fill()
                    c.fillStyle = "#0c2f3f"
                    c.beginPath()
                    c.arc(-6, -20, 3.2, 0, 7)
                    c.fill()
                    c.fillStyle = "rgba(255,255,255,.5)"
                    c.beginPath()
                    c.ellipse(-14, 4, 10, 6, -0.4, 0, 7)
                    c.fill()
                    if h.kind == "gold":
                        c.fillStyle = "#fff"
                        c.font = g.font(700, 12)
                        c.textAlign = "center"
                        c.fillText("x5", 0, 24)
                c.restore()
            c.strokeStyle = "#fff"
            c.lineWidth = 6
            c.beginPath()
            c.ellipse(h.x, h.y + 18, 62, 22, 0, 0.1, Math.PI - 0.1)
            c.stroke()
            c.fillStyle = "rgba(15,23,42,.35)"
            c.font = g.font(700, 13)
            c.textAlign = "center"
            c.fillText(KEYS9[i].toUpperCase(), h.x, h.y + 56)
        S.holes.forEach(_cb8oep_17)
        clock(g, S.time or 0, 110, 36)
        c.textAlign = "right"
        c.fillStyle = "#0891b2"
        c.font = g.font(700, 14)
        c.fillText("POINTS", W - 28, 36)
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 32)
        c.fillText(String(g.score or 0), W - 28, 70)
        if (S.combo or 0) > 2:
            c.fillStyle = "#f97316"
            c.font = g.font(700, 16)
            c.fillText("Combo x" + S.combo, W - 28, 94)
    return window.GameKit.run({"title": ["Duck", "Pop"], "sub": "Pop the ducks as they bob up, and leave the urchins alone!", "bestKey": "vida_duck_best", "unit": " points", "onClose": onClose, "help": ["Click a duck (or press Q W E / A S D / Z X C, like the keys on the keyboard)", "Yellow duck +1  ·  golden duck +5  ·  spiky urchin takes away 4 seconds"], "start": _cb8oep_10, "key": _cb8oep_11, "down": _cb8oep_12, "update": _cb8oep_14, "draw": _cb8oep_16})
window.GameKit.duck = _cb8oep_9
# ================= Slide Runner =================
SY = 430
LANE = 150
sway = lambda y, d: 56 * Math.sin((d * 0.0026) + (y * 0.0055))
laneX = lambda i, y, d: ((W / 2) + ((i - 1) * LANE)) + sway(y, d)
@arrow
def _cb8oep_25(onClose):
    def _cb8oep_26(g):
        g.S = {"lane": 1, "tx": 1, "x": 1, "d": 0, "v": 330, "items": [], "nextY": -60, "lives": 3, "inv": 0, "rings": 0}
    def _cb8oep_27(g, k, down):
        S = g.S
        if not down:
            return
        if (k == "ArrowLeft") or (k == "a"):
            S.lane = Math.max(0, S.lane - 1)
        elif (k == "ArrowRight") or (k == "d"):
            S.lane = Math.min(2, S.lane + 1)
    def _cb8oep_28(g, p):
        S = g.S
        S.lane = clamp(S.lane + ((-1) if (p.x < (W / 2)) else 1), 0, 2)
    def _cb8oep_29(g, dt):
        S = g.S
        S.v = Math.min(760, 330 + (S.d * 0.016))
        S.d += S.v * dt
        S.inv = Math.max(0, S.inv - dt)
        g.score = Math.floor(S.d / 20) + (S.rings * 25)
        S.x += (S.lane - S.x) * Math.min(1, dt * 14)
        @arrow
        def _cb8oep_30(o):
            o.y += S.v * dt
        S.items.forEach(_cb8oep_30)
        S.nextY += S.v * dt
        while S.nextY > 0:
            S.nextY -= rnd(230, 330) - Math.min(90, S.d * 0.004)
            const free = Math.floor(Math.random() * 3)
            const n = 2 if (Math.random() < (0.35 + Math.min(0.3, S.d * 0.00005))) else 1
            const used = [free]
            cfor let k = 0; k < n; k += 1:
                let ln
                do:
                    ln = Math.floor(Math.random() * 3)
                while used.includes(ln)
                used.push(ln)
                S.items.push({"lane": ln, "y": S.nextY - 80, "type": "float", "rot": rnd(0, 6)})
            if Math.random() < 0.7:
                S.items.push({"lane": free, "y": (S.nextY - 80) - rnd(0, 60), "type": "ring"})
        cfor let i = S.items.length - 1; i >= 0; i -= 1:
            const o = S.items[i]
            if o.y > (H + 60):
                S.items.splice(i, 1)
                continue
            if (Math.abs(o.y - SY) < 38) and (Math.abs(o.lane - S.x) < 0.45):
                if o.type == "ring":
                    S.items.splice(i, 1)
                    S.rings += 1
                    g.tone(900 + (S.rings * 15), 0.1, "sine", 0.06)
                    g.burst(laneX(o.lane, SY, S.d), SY, 10, ["#f97316", "#fff"], 220)
                elif S.inv <= 0:
                    S.items.splice(i, 1)
                    S.lives -= 1
                    S.inv = 1.4
                    g.shake = 0.25
                    g.tone(170, 0.3, "sawtooth", 0.06)
                    g.burst(laneX(o.lane, SY, S.d), SY, 16, ["#fff", "#22d3ee"], 300)
                    g.say("Bump!" if (S.lives > 0) else "Wipeout!", 0.8)
                    if S.lives <= 0:
                        g.over(("Wipeout! You scored " + g.score) + " points")
                        return
    def _cb8oep_31(g):
        c = g.c
        S = g.S
        t = g.t
        if S.d == None:
            S.d = 0
            S.x = 1
            S.items = []
            S.lives = 3
            S.inv = 0
            S.rings = 0
            S.lane = 1
        c.fillStyle = "#f4fcfe"
        c.fillRect(0, 0, W, H)
        d = S.d
        cfor let y = 0; y <= H; y += 6:
            const cx = (W / 2) + sway(y, d)
            const half = LANE * 1.55
            c.fillStyle = "#18c5e2"
            c.fillRect(cx - half, y, half * 2, 7)
        cfor let y = 0; y <= H; y += 6:
            const cx = (W / 2) + sway(y, d)
            const half = LANE * 1.55
            c.fillStyle = "rgba(255,255,255,.12)"
            c.fillRect((cx - 18) - ((((y * 3) + (d * 0.5)) % 90) * 0), y, 36, 7)
            const seg = Math.floor((y + (d * 0.9)) / 60) % 2
            c.fillStyle = "#f97316" if seg else "#ffffff"
            c.fillRect((cx - half) - 16, y, 16, 7)
            c.fillRect(cx + half, y, 16, 7)
        c.strokeStyle = "rgba(255,255,255,.35)"
        c.lineWidth = 3
        c.setLineDash([18, 26])
        c.lineDashOffset = (-d) * 0.6
        cfor let k = -1; k <= 1; k += 2:
            c.beginPath()
            cfor let y = 0; y <= H; y += 8:
                const x = ((W / 2) + ((k * LANE) * 0.5)) + sway(y, d)
                c.lineTo(x, y) if y else c.moveTo(x, y)
            c.stroke()
        c.setLineDash([])
        @arrow
        def _cb8oep_32(o):
            const x = laneX(o.lane, o.y, d)
            const y = o.y
            if o.type == "ring":
                c.strokeStyle = "#f97316"
                c.lineWidth = 9
                c.beginPath()
                c.arc(x, y, 20 + (Math.sin((t * 6) + o.y) * 1.5), 0, 7)
                c.stroke()
                c.strokeStyle = "#fff"
                c.lineWidth = 3
                c.beginPath()
                c.arc(x, y, 20, 0.4, 1.9)
                c.stroke()
            else:
                c.fillStyle = "rgba(8,80,110,.25)"
                c.beginPath()
                c.ellipse(x + 4, y + 8, 40, 30, 0, 0, 7)
                c.fill()
                cfor let k = 0; k < 8; k += 1:
                    c.fillStyle = "#fff" if (k % 2) else "#f97316"
                    c.beginPath()
                    c.moveTo(x, y)
                    c.arc(x, y, 38, ((k * Math.PI) / 4) + o.rot, (((k + 1) * Math.PI) / 4) + o.rot)
                    c.closePath()
                    c.fill()
                c.fillStyle = "#18c5e2"
                c.beginPath()
                c.arc(x, y, 17, 0, 7)
                c.fill()
        S.items.slice().sort(lambda a, b: a.y - b.y).forEach(_cb8oep_32)
        px = ((W / 2) + ((S.x - 1) * LANE)) + sway(SY, d)
        if (S.inv <= 0) or (Math.floor(t * 14) % 2):
            c.save()
            c.translate(px, SY)
            c.rotate(((S.lane - S.x) * (-0.25)) + (sway(SY, d + 40) / 400))
            c.fillStyle = "rgba(8,80,110,.25)"
            c.beginPath()
            c.ellipse(4, 10, 30, 42, 0, 0, 7)
            c.fill()
            c.fillStyle = "#f97316"
            g.rr(-24, -36, 48, 74, 20)
            c.fill()
            c.fillStyle = "#ffd7b8"
            c.beginPath()
            c.arc(0, -16, 12, 0, 7)
            c.fill()
            c.fillStyle = "#22d3ee"
            g.rr(-14, -6, 28, 34, 12)
            c.fill()
            c.fillStyle = "rgba(255,255,255,.55)"
            c.beginPath()
            c.ellipse(-3, -20, 5, 3, 0, 0, 7)
            c.fill()
            c.restore()
        c.textAlign = "left"
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 14)
        c.fillText("POINTS", 110, 36)
        c.font = g.font(700, 32)
        c.fillText(String(g.score or 0), 110, 70)
        c.textAlign = "right"
        c.fillStyle = "#0891b2"
        c.font = g.font(700, 14)
        c.fillText("DROPS", W - 24, 36)
        cfor let i = 0; i < 3; i += 1:
            const x = (W - 36) - (i * 30)
            const on = i < S.lives
            c.fillStyle = "#22d3ee" if on else "rgba(148,163,184,.45)"
            c.beginPath()
            c.moveTo(x, 44)
            c.bezierCurveTo(x + 12, 58, x + 10, 70, x, 70)
            c.bezierCurveTo(x - 10, 70, x - 12, 58, x, 44)
            c.fill()
    return window.GameKit.run({"title": ["Slide", "Runner"], "sub": "Whoosh down the water slide, dodge the floaties and grab the rings!", "bestKey": "vida_slide_best", "unit": " points", "onClose": onClose, "help": ["Change lane with Left and Right (or A and D), or click the left or right side", "Orange rings are worth points  ·  hit a floatie and you lose a drop  ·  the slide gets faster"], "start": _cb8oep_26, "key": _cb8oep_27, "down": _cb8oep_28, "update": _cb8oep_29, "draw": _cb8oep_31})
window.GameKit.slide = _cb8oep_25
