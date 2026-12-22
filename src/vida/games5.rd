# radix: js wrap
# Vida games, part 10: four games built around ideas of their own.
# Echo Swimmers (a time loop: your earlier runs come back as echoes that help you), Tween Tuner (copy a hidden motion by tuning an easing curve, the same curves Vida animates with),
# Duck Ripples (herd ducklings with expanding waves) and Noodle Swing (swing on a pool noodle from hook to hook).
js("'use strict'")
W = 960
H = 540
rnd = lambda a, b: a + (Math.random() * (b - a))
clamp = lambda v, a, b: Math.max(a, Math.min(b, v))
TAU = Math.PI * 2
@arrow
def _cb9ydr_1(g):
    c = g.c
    c.fillStyle = "rgba(6,182,212,.13)"
    cfor let x = 20; x < W; x += 34:
        cfor let y = 14; y < H; y += 34:
            c.beginPath()
            c.arc(x, y, 2, 0, 7)
            c.fill()
dots = _cb9ydr_1
@arrow
def _cb9ydr_2(g, label, val, x, y, right):
    c = g.c
    c.textAlign = "right" if right else "left"
    c.fillStyle = "#0891b2"
    c.font = g.font(700, 14)
    c.fillText(label, x, y)
    c.fillStyle = "#0c2f3f"
    c.font = g.font(700, 30)
    c.fillText(String(val), x, y + 32)
stat = _cb9ydr_2
@arrow
def _cb9ydr_3(c, x, y, col, a):
    c.save()
    c.globalAlpha = 1 if (a == None) else a
    c.translate(x, y)
    c.fillStyle = "rgba(8,80,110,.22)"
    c.beginPath()
    c.ellipse(3, 8, 15, 11, 0, 0, 7)
    c.fill()
    c.fillStyle = "#f97316"
    c.beginPath()
    c.ellipse(-7, 9, 5, 6, 0, 0, 7)
    c.ellipse(7, 9, 5, 6, 0, 0, 7)
    c.fill()
    c.fillStyle = col
    c.beginPath()
    c.arc(0, 0, 15, 0, 7)
    c.fill()
    c.fillStyle = "rgba(255,255,255,.55)"
    c.beginPath()
    c.ellipse(-4, -6, 6, 3.5, -0.5, 0, 7)
    c.fill()
    c.fillStyle = "#0c2f3f"
    c.beginPath()
    c.arc(-5, -1, 2.3, 0, 7)
    c.arc(5, -1, 2.3, 0, 7)
    c.fill()
    c.restore()
swimmer = _cb9ydr_3
# ================= Echo Swimmers: a time loop =================
ER = 14
ESP = 205
ETOP = 96
EBOT = 504
ESTEP = 1 / 60
ELIM = 26
def echoLevel(n):
    G = Math.min(3, 1 + Math.floor((n - 1) / 2))
    gates = []
    plates = []
    cfor let i = 0; i < G; i += 1:
        gates.push((W * (i + 1)) / (G + 1))
        const x0 = gates[i - 1] if i else 0
        plates.push({"x": ((x0 + gates[i]) / 2) + rnd(-40, 40), "y": rnd(ETOP + 40, EBOT - 40)})
    return {"G": G, "gates": gates, "plates": plates, "exit": {"x": W - 70, "y": rnd(ETOP + 60, EBOT - 60)}, "maxRuns": G + 2}
def echoRun(g):
    S = g.S
    S.rec = []
    S.f = 0
    S.p = {"x": 60, "y": (ETOP + EBOT) / 2}
    S.runT = 0
def echoNew(g, n):
    S = g.S
    S.n = n
    S.L = echoLevel(n)
    S.ghosts = []
    S.run = 1
    S.acc = 0
    echoRun(g)
ghostPos = lambda gh, f: gh[Math.min(f, gh.length - 1)] or [60, 300]
def plateOn(S, i):
    pl = S.L.plates[i]
    if Math.hypot(S.p.x - pl.x, S.p.y - pl.y) < 28:
        return True
    @arrow
    def _cb9ydr_4(gh):
        const q = ghostPos(gh, S.f)
        return Math.hypot(q[0] - pl.x, q[1] - pl.y) < 28
    return S.ghosts.some(_cb9ydr_4)
def echoEnd(g, why):
    S = g.S
    if S.rec.length < 20:
        return
    S.ghosts.push(S.rec.slice())
    S.run += 1
    g.tone(380, 0.15, "triangle", 0.06)
    if S.run > S.L.maxRuns:
        g.over((("Out of runs on level " + S.n) + ". Levels cleared: ") + g.score)
        return
    g.say(why or "Run saved, it will repeat as an echo", 1.2)
    echoRun(g)
def echoStep(g):
    S = g.S
    L = S.L
    ax = 0
    ay = 0
    if g.keys.ArrowLeft or g.keys.a:
        ax -= 1
    if g.keys.ArrowRight or g.keys.d:
        ax += 1
    if g.keys.ArrowUp or g.keys.w:
        ay -= 1
    if g.keys.ArrowDown or g.keys.s:
        ay += 1
    if (((not ax) and (not ay)) and S.md) and g.mouse:
        const dx = g.mouse.x - S.p.x
        const dy = g.mouse.y - S.p.y
        const d = Math.hypot(dx, dy)
        if d > 10:
            ax = dx / d
            ay = dy / d
    l = Math.hypot(ax, ay) or 1
    ax = ((ax / l) * ESP) * ESTEP
    ay = ((ay / l) * ESP) * ESTEP
    open = L.gates.map(lambda _, i: plateOn(S, i))
    nx = clamp(S.p.x + ax, ER, W - ER)
    ny = clamp(S.p.y + ay, ETOP + ER, EBOT - ER)
    @arrow
    def _cb9ydr_5(gx, i):
        if (not open[i]) and (((S.p.x < gx) and (nx > ((gx - ER) - 7))) or ((S.p.x > gx) and (nx < ((gx + ER) + 7)))):
            nx = ((gx - ER) - 7) if (S.p.x < gx) else ((gx + ER) + 7)
    L.gates.forEach(_cb9ydr_5)
    S.p.x = nx
    S.p.y = ny
    S.rec.push([nx, ny])
    S.f += 1
    S.runT += ESTEP
    S.open = open
    if Math.hypot(S.p.x - L.exit.x, S.p.y - L.exit.y) < 30:
        g.score = S.n
        g.say(("Level " + S.n) + " cleared!", 1.4)
        g.tone(880, 0.3, "sine", 0.08)
        g.burst(L.exit.x, L.exit.y, 28, ["#22d3ee", "#f97316", "#fff"], 360)
        echoNew(g, S.n + 1)
        return
    if S.runT >= ELIM:
        echoEnd(g, "Time is up, run saved")
@arrow
def _cb9ydr_15(onClose):
    def _cb9ydr_16(g):
        g.S = {"md": False}
        g.score = 0
        echoNew(g, 1)
    def _cb9ydr_17(g, k, down):
        if down and ((k == " ") or (k == "Enter")):
            echoEnd(g)
    def _cb9ydr_18(g):
        g.S.md = True
    def _cb9ydr_19(g):
        g.S.md = False
    def _cb9ydr_20(g, dt):
        S = g.S
        S.acc += dt
        while (S.acc >= ESTEP) and (g.mode == "play"):
            S.acc -= ESTEP
            echoStep(g)
    def _cb9ydr_21(g):
        c = g.c
        S = g.S
        t = g.t
        if not S.L:
            S.L = echoLevel(1)
            S.ghosts = []
            S.p = {"x": 60, "y": 300}
            S.f = 0
            S.runT = 0
            S.run = 1
            S.n = 1
            S.open = []
        L = S.L
        c.fillStyle = "#f4fcfe"
        c.fillRect(0, 0, W, H)
        dots(g)
        wg = c.createLinearGradient(0, ETOP, 0, EBOT)
        wg.addColorStop(0, "#4be0f4")
        wg.addColorStop(1, "#0fb4d4")
        c.fillStyle = wg
        c.fillRect(0, ETOP, W, EBOT - ETOP)
        c.strokeStyle = "rgba(255,255,255,.22)"
        c.lineWidth = 2
        cfor let k = 0; k < 5; k += 1:
            c.beginPath()
            cfor let x = 0; x <= W; x += 14:
                const y = ((ETOP + 40) + (k * 80)) + (Math.sin(((t * 1.4) + (x * 0.04)) + k) * 5)
                c.lineTo(x, y) if x else c.moveTo(x, y)
            c.stroke()
        @arrow
        def _cb9ydr_22(pl, i):
            on = S.open and S.open[i]
            c.fillStyle = "rgba(8,80,110,.25)"
            c.beginPath()
            c.arc(pl.x + 2, pl.y + 4, 28, 0, 7)
            c.fill()
            c.fillStyle = "#22d3ee" if on else "#f97316"
            c.beginPath()
            c.arc(pl.x, pl.y, 26, 0, 7)
            c.fill()
            c.strokeStyle = "#fff"
            c.lineWidth = 4
            c.stroke()
            c.fillStyle = "#fff"
            c.font = g.font(700, 20)
            c.textAlign = "center"
            c.fillText(String(i + 1), pl.x, pl.y + 7)
        L.plates.forEach(_cb9ydr_22)
        @arrow
        def _cb9ydr_23(gx, i):
            on = S.open and S.open[i]
            if on:
                c.fillStyle = "rgba(255,255,255,.28)"
                c.fillRect(gx - 7, ETOP, 14, EBOT - ETOP)
                c.setLineDash([8, 10])
                c.strokeStyle = "#fff"
                c.lineWidth = 2
                c.beginPath()
                c.moveTo(gx, ETOP)
                c.lineTo(gx, EBOT)
                c.stroke()
                c.setLineDash([])
            else:
                cfor let y = ETOP; y < EBOT; y += 24:
                    c.fillStyle = "#fff" if ((y / 24) % 2) else "#f97316"
                    c.fillRect(gx - 7, y, 14, Math.min(24, EBOT - y))
            c.fillStyle = "#0c2f3f"
            c.font = g.font(700, 14)
            c.textAlign = "center"
            c.fillText("GATE " + (i + 1), gx, ETOP - 10)
        L.gates.forEach(_cb9ydr_23)
        cfor let k = 0; k < 8; k += 1:
            c.fillStyle = "#fff" if (k % 2) else "#f97316"
            c.beginPath()
            c.moveTo(L.exit.x, L.exit.y)
            c.arc(L.exit.x, L.exit.y, 30, ((k * Math.PI) / 4) + t, (((k + 1) * Math.PI) / 4) + t)
            c.closePath()
            c.fill()
        c.fillStyle = "#18c5e2"
        c.beginPath()
        c.arc(L.exit.x, L.exit.y, 14, 0, 7)
        c.fill()
        @arrow
        def _cb9ydr_24(gh, i):
            const q = ghostPos(gh, S.f)
            swimmer(c, q[0], q[1], ["#7dd3fc", "#fdba74", "#a7f3d0"][i % 3], 0.55)
            c.fillStyle = "#0c2f3f"
            c.font = g.font(700, 11)
            c.textAlign = "center"
            c.fillText("echo " + (i + 1), q[0], q[1] - 22)
        S.ghosts.forEach(_cb9ydr_24)
        swimmer(c, S.p.x, S.p.y, "#0891b2")
        c.fillStyle = "#f97316"
        c.beginPath()
        c.moveTo(S.p.x - 6, S.p.y - 28)
        c.lineTo(S.p.x + 6, S.p.y - 28)
        c.lineTo(S.p.x, S.p.y - 20)
        c.closePath()
        c.fill()
        stat(g, "LEVEL", S.n, 110, 36)
        c.textAlign = "center"
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 16)
        c.fillText((((((("Run " + S.run) + " of ") + L.maxRuns) + "  ·  ") + S.ghosts.length) + " echo") + ("" if (S.ghosts.length == 1) else "es"), W / 2, 36)
        c.fillStyle = "rgba(15,23,42,.12)"
        g.rr((W / 2) - 120, 50, 240, 10, 5)
        c.fill()
        c.fillStyle = "#f97316" if (S.runT > (ELIM - 6)) else "#22d3ee"
        g.rr((W / 2) - 120, 50, Math.max(8, 240 * (1 - (S.runT / ELIM))), 10, 5)
        c.fill()
        c.fillStyle = "#64748b"
        c.font = "600 14px Inter, system-ui, sans-serif"
        c.fillText("Space ends this run and turns it into an echo that repeats it", W / 2, 526)
    return window.GameKit.run({"title": ["Echo", "Swimmers"], "sub": "Your last runs come back as echoes. Team up with yourself!", "bestKey": "vida_echo_best", "unit": " levels", "onClose": onClose, "help": ["Swim with the arrow keys or WASD  ·  stand on a plate to open its gate  ·  reach the ring", "Press Space to end a run: it replays as an echo, so an echo can hold a plate while you swim through"], "start": _cb9ydr_16, "key": _cb9ydr_17, "down": _cb9ydr_18, "up": _cb9ydr_19, "update": _cb9ydr_20, "draw": _cb9ydr_21})
window.GameKit.echo = _cb9ydr_15
# ================= Tween Tuner: copy a hidden motion =================
TUNES = [{"kind": "power", "sl": [["p", "Strength", 1, 6, 0.25], ["mode", "Mode (0 in, 1 out, 2 both)", 0, 2, 1]]}, {"kind": "spring", "sl": [["damp", "Damping", 0.1, 1, 0.05], ["freq", "Bounces", 1, 8, 0.5]]}, {"kind": "wave", "sl": [["amp", "Wave height", -0.6, 0.6, 0.05], ["cyc", "Waves", 1, 5, 1]]}, {"kind": "wave", "sl": [["amp", "Wave height", -0.6, 0.6, 0.05], ["cyc", "Waves", 1, 5, 1], ["round", "Roundness", 0, 1, 0.1]]}, {"kind": "wave", "sl": [["amp", "Wave height", -0.6, 0.6, 0.05], ["cyc", "Waves", 1, 5, 1], ["round", "Roundness", 0, 1, 0.1], ["skew", "Skew", -1, 1, 0.1]]}]
q = lambda v, st, lo: (Math.round((v - lo) / st) * st) + lo
r2 = lambda v: Math.round(v * 100) / 100
def tuneParams(kind, vals):
    p = Object.assign({}, window.Vida.EASE_TYPES[kind].def)
    @arrow
    def _cb9ydr_25(k):
        if k == "cyc":
            p.wl = 1 / vals[k]
        else:
            p[k] = vals[k]
    Object.keys(vals).forEach(_cb9ydr_25)
    return p
@arrow
def _cb9ydr_26(kind, vals):
    T = window.Vida.EASE_TYPES[kind]
    p = tuneParams(kind, vals)
    return lambda u: T.fn(u, p)
tuneFn = _cb9ydr_26
def tuneRound(g, n):
    S = g.S
    d = TUNES[n]
    S.n = n
    S.d = d
    S.tgt = {}
    S.mine = {}
    js(r"""d.sl.forEach(([k, , lo, hi, st]) => { let v = q(rnd(lo, hi), st, lo); if (k === 'amp' && Math.abs(v) < 0.2) v = v < 0 ? -0.3 : 0.3; if (k === 'p' && v < 1.5) v = 3; S.tgt[k] = r2(clamp(v, lo, hi)); S.mine[k] = r2(q((lo + hi) / 2, st, lo)); });""")
    S.phase = "play"
    S.rev = 0
    S.peek = 0
    S.hint = False
    S.drag = -1
SLX0 = 560
SLX1 = 890
SLY = lambda i: 150 + (i * 76)
def tuneScore(S):
    a = tuneFn(S.d.kind, S.tgt)
    b = tuneFn(S.d.kind, S.mine)
    e = 0
    cfor let i = 0; i <= 80; i += 1:
        e += Math.abs(a(i / 80) - b(i / 80))
    e /= 81
    return Math.max(0, Math.round(100 * (1 - (e / 0.18)))) - (20 if S.hint else 0)
def tuneLock(g):
    S = g.S
    if S.phase != "play":
        return
    S.res = Math.max(0, tuneScore(S))
    g.score += S.res
    S.phase = "rev"
    S.rev = 2.6
    g.tone(880 if (S.res > 80) else 400, 0.25, "sine", 0.07)
    g.say("Spot on!" if (S.res >= 95) else ("Very close!" if (S.res >= 70) else "Not quite"), 1.2)
def drawCurve(c, g, f, x, y, w, h, col, width, dash):
    c.strokeStyle = col
    c.lineWidth = width
    c.setLineDash(dash or [])
    c.beginPath()
    cfor let i = 0; i <= 100; i += 1:
        const v = f(i / 100)
        const px = x + ((w * i) / 100)
        const py = ((y + h) - ((clamp(v, -0.8, 1.8) * h) * 0.55)) - (h * 0.22)
        c.lineTo(px, py) if i else c.moveTo(px, py)
    c.stroke()
    c.setLineDash([])
@arrow
def _cb9ydr_35(onClose):
    def _cb9ydr_36(g):
        g.S = {}
        g.score = 0
        tuneRound(g, 0)
    def _cb9ydr_37(g, k, down):
        S = g.S
        if not down:
            return
        if (k == " ") or (k == "Enter"):
            tuneLock(g)
        elif (k == "h") and (S.phase == "play"):
            S.peek = 2
            S.hint = True
    def _cb9ydr_38(g, p):
        S = g.S
        if S.phase != "play":
            return
        if (p.x > (SLX0 - 30)) and (p.x < (SLX1 + 30)):
            cfor let i = 0; i < S.d.sl.length; i += 1:
                if Math.abs(p.y - SLY(i)) < 30:
                    S.drag = i
                    tuneDrag(S, i, p.x)
                    return
        if ((p.x > 560) and (p.y > 420)) and (p.y < 500):
            tuneLock(g)
    def _cb9ydr_39(g, p):
        S = g.S
        if S.drag >= 0:
            tuneDrag(S, S.drag, p.x)
    def _cb9ydr_40(g):
        g.S.drag = -1
    def _cb9ydr_41(g, dt):
        S = g.S
        S.peek = Math.max(0, S.peek - dt)
        if S.phase == "rev":
            S.rev -= dt
            if S.rev <= 0:
                if S.n >= (TUNES.length - 1):
                    g.over(("You scored " + g.score) + " of 500 points")
                    return
                tuneRound(g, S.n + 1)
    def _cb9ydr_42(g):
        c = g.c
        S = g.S
        t = g.t
        if not S.d:
            S.d = TUNES[0]
            S.tgt = {"p": 3, "mode": 2}
            S.mine = {"p": 3, "mode": 2}
            S.phase = "play"
            S.n = 0
            S.peek = 0
            S.drag = -1
            S.rev = 0
        c.fillStyle = "#f4fcfe"
        c.fillRect(0, 0, W, H)
        dots(g)
        ft = tuneFn(S.d.kind, S.tgt)
        fm = tuneFn(S.d.kind, S.mine)
        cyc = t % 3.2
        u = clamp((cyc - 0.5) / 2, 0, 1)
        TX0 = 90
        TX1 = 470
        js(r"""[['TARGET', 180, '#f97316', ft(u)], ['YOURS', 270, '#0891b2', fm(u)]].forEach(([lab, y, col, v]) => { c.fillStyle = 'rgba(15,23,42,.07)'; g.rr(TX0 - 30, y - 20, TX1 - TX0 + 60, 40, 20); c.fill(); c.fillStyle = '#64748b'; c.font = g.font(700, 12); c.textAlign = 'left'; c.fillText(lab, TX0 - 22, y - 28); const x = TX0 + (TX1 - TX0) * v; c.fillStyle = col; c.beginPath(); c.arc(x, y, 16, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.6)'; c.beginPath(); c.ellipse(x - 5, y - 6, 6, 3.5, -0.5, 0, 7); c.fill(); });""")
        c.strokeStyle = "rgba(100,116,139,.35)"
        c.lineWidth = 2
        c.setLineDash([5, 6])
        @arrow
        def _cb9ydr_43(x):
            c.beginPath()
            c.moveTo(x, 150)
            c.lineTo(x, 300)
            c.stroke()
        [TX0, TX1].forEach(_cb9ydr_43)
        c.setLineDash([])
        c.fillStyle = "#fff"
        g.rr(60, 330, 420, 180, 18)
        c.fill()
        c.strokeStyle = "#d7f3f8"
        c.lineWidth = 2
        c.stroke()
        c.strokeStyle = "#e2e8f0"
        c.lineWidth = 1
        c.beginPath()
        c.moveTo(80, (330 + 180) - (180 * 0.22))
        c.lineTo(460, (330 + 180) - (180 * 0.22))
        c.moveTo(80, ((330 + 180) - (180 * 0.22)) - (180 * 0.55))
        c.lineTo(460, ((330 + 180) - (180 * 0.22)) - (180 * 0.55))
        c.stroke()
        if (S.peek > 0) or (S.phase == "rev"):
            drawCurve(c, g, ft, 80, 330, 380, 180, "#f97316", 4, [8, 6])
        drawCurve(c, g, fm, 80, 330, 380, 180, "#06b6d4", 5)
        c.fillStyle = "#64748b"
        c.font = "600 12px Inter, system-ui, sans-serif"
        c.textAlign = "left"
        c.fillText("your curve", 76, 346)
        js(r"""S.d.sl.forEach(([k, lab, lo, hi, st], i) => { const y = SLY(i), v = S.mine[k], f = (v - lo) / (hi - lo); c.textAlign = 'left'; c.fillStyle = '#0c2f3f'; c.font = g.font(700, 15); c.fillText(lab, SLX0, y - 16); c.textAlign = 'right'; c.fillStyle = '#0891b2'; c.fillText(String(v), SLX1, y - 16); c.fillStyle = 'rgba(15,23,42,.1)'; g.rr(SLX0, y - 4, SLX1 - SLX0, 8, 4); c.fill(); c.fillStyle = '#22d3ee'; g.rr(SLX0, y - 4, Math.max(8, (SLX1 - SLX0) * f), 8, 4); c.fill(); c.fillStyle = '#fff'; c.strokeStyle = '#f97316'; c.lineWidth = 4; c.beginPath(); c.arc(SLX0 + (SLX1 - SLX0) * f, y, 12, 0, 7); c.fill(); c.stroke(); });""")
        if S.phase == "play":
            c.fillStyle = "#f97316"
            g.rr(SLX0 + 40, 432, 250, 52, 26)
            c.fill()
            c.fillStyle = "#fff"
            c.font = g.font(700, 20)
            c.textAlign = "center"
            c.fillText("Lock in  (Space)", SLX0 + 165, 465)
        else:
            c.textAlign = "center"
            c.fillStyle = "#0c2f3f"
            c.font = g.font(700, 34)
            c.fillText(S.res + " points", SLX0 + 165, 458)
        stat(g, "ROUND", ((S.n + 1) + " / ") + TUNES.length, 110, 36)
        stat(g, "POINTS", g.score or 0, W - 24, 36, True)
    return window.GameKit.run({"title": ["Tween", "Tuner"], "sub": "Make your ball move exactly like the orange one!", "bestKey": "vida_tune_best", "unit": " points", "onClose": onClose, "help": ["Drag the sliders until your ball (blue) copies the orange ball, then press Space to lock in", "These are the same curves Vida uses to animate  ·  press H to peek at the answer (-20 points)"], "start": _cb9ydr_36, "key": _cb9ydr_37, "down": _cb9ydr_38, "move": _cb9ydr_39, "up": _cb9ydr_40, "update": _cb9ydr_41, "draw": _cb9ydr_42})
window.GameKit.tune = _cb9ydr_35
def tuneDrag(S, i, x):
    js(r"""const [k, , lo, hi, st] = S.d.sl[i], f = clamp((x - SLX0) / (SLX1 - SLX0), 0, 1);""")
    declare k, lo, hi, st, f
    S.mine[k] = r2(clamp(q(lo + ((hi - lo) * f), st, lo), lo, hi))
# ================= Duck Ripples: herd the ducklings with waves =================
RGOAL = {"x": 820, "y": 270, "r": 78}
RMAX = 330
RSPEED = 240
def ripLevel(n):
    nd = Math.min(8, 3 + n)
    ducks = []
    rocks = []
    cfor let i = 0; i < Math.min(3, Math.floor(n / 2)); i += 1:
        rocks.push({"x": rnd(340, 600), "y": rnd(120, 440), "r": rnd(28, 44)})
    cfor let i = 0; i < nd; i += 1:
        let x
        let y
        let tries = 0
        do:
            x = rnd(60, 520)
            y = rnd(70, 470)
            tries += 1
        while (tries < 30) and rocks.some(lambda k: Math.hypot(k.x - x, k.y - y) < (k.r + 30))
        ducks.push({"x": x, "y": y, "vx": 0, "vy": 0})
    return {"ducks": ducks, "rocks": rocks, "clicks": (nd * 3) + 3, "rip": [], "done": 0}
@arrow
def _cb9ydr_54(onClose):
    def _cb9ydr_55(g):
        g.S = {"n": 1, "L": ripLevel(1), "win": 0}
        g.score = 0
    def _cb9ydr_56(g, p):
        S = g.S
        L = S.L
        if (S.win > 0) or (L.clicks <= 0):
            return
        L.clicks -= 1
        L.rip.push({"x": p.x, "y": p.y, "r": 8, "hit": new Set()})
        g.tone(260, 0.2, "sine", 0.06)
    def _cb9ydr_57(g, dt):
        S = g.S
        L = S.L
        cfor let i = L.rip.length - 1; i >= 0; i -= 1:
            const r = L.rip[i]
            r.r += RSPEED * dt
            @arrow
            def _cb9ydr_58(d, j):
                dist = Math.hypot(d.x - r.x, d.y - r.y)
                if (not r.hit.has(j)) and (Math.abs(dist - r.r) < 16):
                    r.hit.add(j)
                    const k = (250 * Math.pow(Math.max(0, 1 - (r.r / RMAX)), 0.7)) * (0.1 if (Math.hypot(d.x - RGOAL.x, d.y - RGOAL.y) < (RGOAL.r - 4)) else 1)
                    const nx = (d.x - r.x) / (dist or 1)
                    const ny = (d.y - r.y) / (dist or 1)
                    d.vx += nx * k
                    d.vy += ny * k
            L.ducks.forEach(_cb9ydr_58)
            if r.r > RMAX:
                L.rip.splice(i, 1)
        inside = 0
        @arrow
        def _cb9ydr_59(d):
            d.x += d.vx * dt
            d.y += d.vy * dt
            calm = Math.hypot(d.x - RGOAL.x, d.y - RGOAL.y) < RGOAL.r
            fr = Math.pow(0.5, dt * (6 if calm else 2.2))
            d.vx *= fr
            d.vy *= fr
            if d.x < 22:
                d.x = 22
                d.vx = Math.abs(d.vx) * 0.6
            if d.x > (W - 22):
                d.x = W - 22
                d.vx = (-Math.abs(d.vx)) * 0.6
            if d.y < 70:
                d.y = 70
                d.vy = Math.abs(d.vy) * 0.6
            if d.y > (H - 22):
                d.y = H - 22
                d.vy = (-Math.abs(d.vy)) * 0.6
            @arrow
            def _cb9ydr_60(k):
                dx = d.x - k.x
                dy = d.y - k.y
                dd = Math.hypot(dx, dy)
                m = k.r + 16
                if dd < m:
                    const nx = dx / (dd or 1)
                    const ny = dy / (dd or 1)
                    d.x = k.x + (nx * m)
                    d.y = k.y + (ny * m)
                    const vn = (d.vx * nx) + (d.vy * ny)
                    if vn < 0:
                        d.vx -= (1.6 * vn) * nx
                        d.vy -= (1.6 * vn) * ny
            L.rocks.forEach(_cb9ydr_60)
            if Math.hypot(d.x - RGOAL.x, d.y - RGOAL.y) < (RGOAL.r - 10):
                inside += 1
        L.ducks.forEach(_cb9ydr_59)
        L.done = inside
        if S.win > 0:
            S.win -= dt
            if S.win <= 0:
                S.n += 1
                S.L = ripLevel(S.n)
            return
        if inside == L.ducks.length:
            g.score = S.n
            S.win = 1.4
            g.say("Everyone is safe!", 1.3)
            g.tone(880, 0.3, "sine", 0.08)
            g.burst(RGOAL.x, RGOAL.y, 30, ["#22d3ee", "#f97316", "#fff"], 340)
        elif ((L.clicks <= 0) and (L.rip.length == 0)) and L.ducks.every(lambda d: Math.hypot(d.vx, d.vy) < 8):
            g.over((("Out of ripples on level " + S.n) + ". Levels cleared: ") + g.score)
    def _cb9ydr_61(g):
        c = g.c
        S = g.S
        t = g.t
        if not S.L:
            S.n = 1
            S.L = ripLevel(1)
            S.win = 0
        L = S.L
        wg = c.createLinearGradient(0, 60, 0, H)
        wg.addColorStop(0, "#4be0f4")
        wg.addColorStop(1, "#0fb4d4")
        c.fillStyle = "#f4fcfe"
        c.fillRect(0, 0, W, H)
        dots(g)
        c.fillStyle = wg
        g.rr(0, 60, W, H - 60, 0)
        c.fill()
        c.strokeStyle = "rgba(255,255,255,.2)"
        c.lineWidth = 2
        cfor let k = 0; k < 7; k += 1:
            c.beginPath()
            cfor let x = 0; x <= W; x += 14:
                const y = (100 + (k * 65)) + (Math.sin(((t * 1.3) + (x * 0.04)) + k) * 5)
                c.lineTo(x, y) if x else c.moveTo(x, y)
            c.stroke()
        cfor let k = 0; k < 16; k += 1:
            c.strokeStyle = "#fff" if (k % 2) else "#f97316"
            c.lineWidth = 12
            c.beginPath()
            c.arc(RGOAL.x, RGOAL.y, RGOAL.r, (k * TAU) / 16, ((k + 1) * TAU) / 16)
            c.stroke()
        c.fillStyle = "rgba(255,255,255,.18)"
        c.beginPath()
        c.arc(RGOAL.x, RGOAL.y, RGOAL.r - 7, 0, 7)
        c.fill()
        c.fillStyle = "#fff"
        c.font = g.font(700, 14)
        c.textAlign = "center"
        c.fillText("CALM WATER", RGOAL.x, RGOAL.y + 5)
        @arrow
        def _cb9ydr_62(k):
            c.fillStyle = "rgba(8,80,110,.25)"
            c.beginPath()
            c.arc(k.x + 4, k.y + 6, k.r, 0, 7)
            c.fill()
            c.fillStyle = "#64748b"
            c.beginPath()
            c.arc(k.x, k.y, k.r, 0, 7)
            c.fill()
            c.fillStyle = "#94a3b8"
            c.beginPath()
            c.arc(k.x - (k.r * 0.25), k.y - (k.r * 0.25), k.r * 0.4, 0, 7)
            c.fill()
        L.rocks.forEach(_cb9ydr_62)
        @arrow
        def _cb9ydr_63(r):
            a = clamp(1 - (r.r / RMAX), 0, 1)
            c.strokeStyle = ("rgba(255,255,255," + (0.25 + (a * 0.6))) + ")"
            c.lineWidth = (6 * a) + 2
            c.beginPath()
            c.arc(r.x, r.y, r.r, 0, 7)
            c.stroke()
            c.strokeStyle = ("rgba(249,115,22," + (a * 0.5)) + ")"
            c.lineWidth = 2
            c.beginPath()
            c.arc(r.x, r.y, r.r - 8, 0, 7)
            c.stroke()
        L.rip.forEach(_cb9ydr_63)
        @arrow
        def _cb9ydr_64(d):
            c.fillStyle = "rgba(8,80,110,.22)"
            c.beginPath()
            c.ellipse(d.x + 3, d.y + 7, 17, 13, 0, 0, 7)
            c.fill()
            c.fillStyle = "#fcd34d"
            c.beginPath()
            c.ellipse(d.x, d.y + 3, 16, 12, 0, 0, 7)
            c.fill()
            c.beginPath()
            c.arc(d.x + 3, d.y - 8, 10, 0, 7)
            c.fill()
            c.fillStyle = "#f97316"
            c.beginPath()
            c.moveTo(d.x + 10, d.y - 9)
            c.lineTo(d.x + 20, d.y - 6)
            c.lineTo(d.x + 10, d.y - 3)
            c.closePath()
            c.fill()
            c.fillStyle = "#0c2f3f"
            c.beginPath()
            c.arc(d.x + 4, d.y - 11, 2, 0, 7)
            c.fill()
        L.ducks.forEach(_cb9ydr_64)
        stat(g, "LEVEL", S.n, 110, 36)
        c.textAlign = "center"
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 16)
        c.fillText(((L.done + " of ") + L.ducks.length) + " ducklings safe", W / 2, 44)
        c.textAlign = "right"
        c.fillStyle = "#0891b2"
        c.font = g.font(700, 14)
        c.fillText("RIPPLES LEFT", W - 24, 36)
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 30)
        c.fillText(String(L.clicks), W - 24, 68)
    return window.GameKit.run({"title": ["Duck", "Ripples"], "sub": "Make waves to herd every duckling into the safe ring!", "bestKey": "vida_ripple_best", "unit": " levels", "onClose": onClose, "help": ["Click on the water to send out a ripple  ·  the wave pushes ducklings away from where you clicked", "Click on the far side of a duckling to nudge it toward the ring  ·  the ring is calm water, ducklings stop there"], "start": _cb9ydr_55, "down": _cb9ydr_56, "update": _cb9ydr_57, "draw": _cb9ydr_61})
window.GameKit.ripple = _cb9ydr_54
# ================= Noodle Swing: swing from hook to hook =================
WATER = 480
GRAV = 900
def hooks(S):
    while S.hk[S.hk.length - 1].x < (S.p.x + 1300):
        const l = S.hk[S.hk.length - 1]
        const gap = clamp(150 + (S.hk.length * 4), 150, 270) + rnd(0, 50)
        S.hk.push({"x": l.x + gap, "y": rnd(70, 190)})
    while (S.hk.length > 3) and (S.hk[1].x < (S.p.x - 600)):
        S.hk.shift()
def nearest(S):
    best = None
    bd = 1e9
    @arrow
    def _cb9ydr_65(h):
        d = Math.hypot(h.x - S.p.x, h.y - S.p.y)
        if (((h.x > (S.p.x - 80)) and (h.y < (S.p.y - 30))) and (d < 360)) and (d < bd):
            bd = d
            best = h
    S.hk.forEach(_cb9ydr_65)
    return best
def attach(g):
    S = g.S
    if S.rope:
        return
    h = nearest(S)
    if not h:
        return
    S.rope = {"h": h, "L": Math.hypot(h.x - S.p.x, h.y - S.p.y)}
    g.tone(520, 0.08, "triangle", 0.05)
@arrow
def _cb9ydr_73(onClose):
    def _cb9ydr_74(g):
        g.S = {"hk": [{"x": 260, "y": 120}, {"x": 440, "y": 150}], "p": {"x": 160, "y": 320, "vx": 130, "vy": 0}, "rope": None, "cam": 0, "best": 0}
        hooks(g.S)
        attach(g)
    def _cb9ydr_75(g, k, down):
        if k == " ":
            if down:
                attach(g)
            else:
                g.S.rope = None
    def _cb9ydr_76(g):
        attach(g)
    def _cb9ydr_77(g):
        g.S.rope = None
    def _cb9ydr_78(g, dt):
        S = g.S
        p = S.p
        cfor let sub = 0; sub < 3; sub += 1:
            const h = dt / 3
            p.vy += GRAV * h
            p.x += p.vx * h
            p.y += p.vy * h
            if S.rope:
                const a = S.rope.h
                const dx = p.x - a.x
                const dy = p.y - a.y
                const d = Math.hypot(dx, dy)
                if d > S.rope.L:
                    const nx = dx / d
                    const ny = dy / d
                    p.x = a.x + (nx * S.rope.L)
                    p.y = a.y + (ny * S.rope.L)
                    const vn = (p.vx * nx) + (p.vy * ny)
                    if vn > 0:
                        p.vx -= vn * nx
                        p.vy -= vn * ny
            if p.y < 24:
                p.y = 24
                p.vy = Math.abs(p.vy) * 0.3
        if S.rope:
            p.vx *= 1 - (0.1 * dt)
            p.vy *= 1 - (0.1 * dt)
        if p.y > WATER:
            g.burst(p.x, WATER, 26, ["#fff", "#22d3ee", "#a5f3fc"], 360)
            g.tone(150, 0.4, "sawtooth", 0.07)
            g.over(("Splash! You swung " + g.score) + " metres")
            return
        S.best = Math.max(S.best, p.x)
        g.score = Math.max(0, Math.floor((S.best - 160) / 40))
        S.cam += ((p.x - 300) - S.cam) * Math.min(1, dt * 6)
        hooks(S)
    def _cb9ydr_79(g):
        c = g.c
        S = g.S
        t = g.t
        if not S.p:
            S.hk = [{"x": 260, "y": 120}]
            S.p = {"x": 160, "y": 320, "vx": 0, "vy": 0}
            S.cam = 0
        cam = S.cam
        p = S.p
        sky = c.createLinearGradient(0, 0, 0, WATER)
        sky.addColorStop(0, "#ffffff")
        sky.addColorStop(1, "#d4f6fb")
        c.fillStyle = sky
        c.fillRect(0, 0, W, H)
        c.fillStyle = "rgba(6,182,212,.13)"
        cfor let x = -((cam * 0.5) % 34); x < W; x += 34:
            cfor let y = 14; y < WATER; y += 34:
                c.beginPath()
                c.arc(x, y, 2, 0, 7)
                c.fill()
        wg = c.createLinearGradient(0, WATER, 0, H)
        wg.addColorStop(0, "#4be0f4")
        wg.addColorStop(1, "#0a9cc0")
        c.fillStyle = wg
        c.fillRect(0, WATER, W, H - WATER)
        c.strokeStyle = "rgba(255,255,255,.4)"
        c.lineWidth = 2
        cfor let k = 0; k < 2; k += 1:
            c.beginPath()
            cfor let x = 0; x <= W; x += 12:
                const y = ((WATER + 14) + (k * 20)) + (Math.sin(((t * 2) + ((x + cam) * 0.04)) + k) * 4)
                c.lineTo(x, y) if x else c.moveTo(x, y)
            c.stroke()
        tgt = nearest(S) if (not S.rope) else None
        @arrow
        def _cb9ydr_80(h):
            const x = h.x - cam
            if (x < (-40)) or (x > (W + 40)):
                return
            c.fillStyle = "rgba(8,80,110,.2)"
            c.beginPath()
            c.arc(x + 3, h.y + 5, 15, 0, 7)
            c.fill()
            c.strokeStyle = "#f97316" if (h == tgt) else "#0891b2"
            c.lineWidth = 7
            c.beginPath()
            c.arc(x, h.y, 13, 0, 7)
            c.stroke()
            c.fillStyle = "#fff"
            c.beginPath()
            c.arc(x, h.y, 4, 0, 7)
            c.fill()
            c.fillStyle = "#0891b2"
            c.fillRect(x - 3, 0, 6, h.y - 14)
        S.hk.forEach(_cb9ydr_80)
        px = p.x - cam
        from_ = S.rope.h if S.rope else tgt
        if from_:
            const hx = from_.x - cam
            c.setLineDash([] if S.rope else [6, 8])
            c.strokeStyle = "#06b6d4" if S.rope else "rgba(249,115,22,.6)"
            c.lineWidth = 9 if S.rope else 3
            c.lineCap = "round"
            c.beginPath()
            c.moveTo(hx, from_.y)
            c.lineTo(px, p.y)
            c.stroke()
            if S.rope:
                c.strokeStyle = "#fff"
                c.lineWidth = 3
                c.setLineDash([8, 14])
                c.beginPath()
                c.moveTo(hx, from_.y)
                c.lineTo(px, p.y)
                c.stroke()
            c.setLineDash([])
        swimmer(c, px, p.y, "#0891b2")
        c.textAlign = "left"
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 14)
        c.fillText("DISTANCE", 110, 36)
        c.font = g.font(700, 32)
        c.fillText(g.score + " m", 110, 70)
        c.textAlign = "right"
        c.fillStyle = "#64748b"
        c.font = "600 14px Inter, system-ui, sans-serif"
        c.fillText("Let go to fly!" if S.rope else "Hold to grab the hook", W - 24, 36)
    return window.GameKit.run({"title": ["Noodle", "Swing"], "sub": "Swing on your pool noodle from hook to hook, and never touch the water!", "bestKey": "vida_swing_best", "unit": " metres", "onClose": onClose, "help": ["Hold the mouse button (or Space) to grab the nearest hook  ·  let go to fly", "Let go at the bottom of the swing to fly far  ·  the hooks get farther apart the longer you swim"], "start": _cb9ydr_74, "key": _cb9ydr_75, "down": _cb9ydr_76, "up": _cb9ydr_77, "update": _cb9ydr_78, "draw": _cb9ydr_79})
window.GameKit.swing = _cb9ydr_73
