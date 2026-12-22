# radix: js wrap
# Vida games, part 9: Splash Beats, a rhythm game (hit each drop on the line in time with the beat).
js("'use strict'")
W = 960
H = 540
rnd = lambda a, b: a + (Math.random() * (b - a))
clamp = lambda v, a, b: Math.max(a, Math.min(b, v))
TAU = Math.PI * 2
def dots(g):
    c = g.c
    c.fillStyle = "rgba(6,182,212,.13)"
    cfor let x = 20; x < W; x += 34:
        cfor let y = 14; y < H; y += 34:
            c.beginPath()
            c.arc(x, y, 2, 0, 7)
            c.fill()
def stat(g, label, val, x, y, right):
    c = g.c
    c.textAlign = "right" if right else "left"
    c.fillStyle = "#0891b2"
    c.font = g.font(700, 14)
    c.fillText(label, x, y)
    c.fillStyle = "#0c2f3f"
    c.font = g.font(700, 30)
    c.fillText(String(val), x, y + 32)
def drops(g, n, y):
    c = g.c
    c.textAlign = "right"
    c.fillStyle = "#0891b2"
    c.font = g.font(700, 14)
    c.fillText("DROPS", W - 24, y)
    cfor let i = 0; i < 3; i += 1:
        const x = (W - 36) - (i * 30)
        const on = i < n
        c.fillStyle = "#22d3ee" if on else "rgba(148,163,184,.45)"
        c.beginPath()
        c.moveTo(x, y + 8)
        c.bezierCurveTo(x + 12, y + 22, x + 10, y + 34, x, y + 34)
        c.bezierCurveTo(x - 10, y + 34, x - 12, y + 22, x, y + 8)
        c.fill()
# ================= Splash Beats: a rhythm game =================
BX0 = 280
BLW = 100
HITY = 430
FALL = 1.25
KEYSB = {"d": 0, "f": 1, "j": 2, "k": 3, "ArrowLeft": 0, "ArrowDown": 1, "ArrowUp": 2, "ArrowRight": 3}
NOTES = [330, 392, 440, 523]
def beatMap():
    out = []
    bpm = 118
    spb = 60 / bpm
    prev = 1
    cfor let b = 4; b < 68; b += 0.5:
        const p = 0.7 if ((b % 1) == 0) else 0.32
        if Math.random() < p:
            prev = ((prev + 1) + Math.floor(Math.random() * 3)) % 4
            out.push({"t": 2.2 + (b * spb), "lane": prev, "hit": 0, "miss": False})
    return {"notes": out, "spb": spb}
def beatHit(g, lane):
    S = g.S
    if S.cd > 0:
        return
    n = S.notes.find(lambda q: (((not q.hit) and (not q.miss)) and (q.lane == lane)) and (Math.abs(q.t - S.T) < 0.15))
    S.flash[lane] = 0.18
    if not n:
        return
    d = Math.abs(n.t - S.T)
    n.hit = 2 if (d < 0.07) else 1
    S.combo += 1
    S.best = Math.max(S.best, S.combo)
    g.score += (300 if (n.hit == 2) else 100) + (Math.min(S.combo, 20) * 5)
    S.j = ["Perfect!" if (n.hit == 2) else "Good", 0.5]
    g.tone(NOTES[lane] * 1.0, 0.14, "triangle", 0.08)
    g.burst((BX0 + (lane * BLW)) + (BLW / 2), HITY, 14 if (n.hit == 2) else 7, ["#f97316", "#fff"] if (lane % 2) else ["#22d3ee", "#fff"], 220)
@arrow
def _cb9be8_8(onClose):
    def _cb9be8_9(g):
        m = beatMap()
        g.S = {"notes": m.notes, "spb": m.spb, "T": -2, "cd": 2, "combo": 0, "best": 0, "flash": [0, 0, 0, 0], "j": ["", 0], "lastBeat": -1}
    def _cb9be8_10(g, k, down):
        if down and (KEYSB[k] != None):
            beatHit(g, KEYSB[k])
    def _cb9be8_11(g, p):
        l = Math.floor((p.x - BX0) / BLW)
        if (l >= 0) and (l < 4):
            beatHit(g, l)
    def _cb9be8_12(g, dt):
        S = g.S
        S.T += dt
        S.cd = Math.max(0, S.cd - dt)
        S.flash = S.flash.map(lambda f: Math.max(0, f - dt))
        S.j[1] = Math.max(0, S.j[1] - dt)
        bt = Math.floor((S.T - 2.2) / S.spb)
        if (S.T > 2.2) and (bt != S.lastBeat):
            S.lastBeat = bt
            g.tone(180 if ((bt % 4) == 0) else 140, 0.05, "sine", 0.03)
        @arrow
        def _cb9be8_13(n):
            if ((not n.hit) and (not n.miss)) and ((S.T - n.t) > 0.15):
                n.miss = True
                S.combo = 0
                S.j = ["Miss", 0.5]
        S.notes.forEach(_cb9be8_13)
        last = S.notes[S.notes.length - 1]
        if S.T > (last.t + 1.2):
            const hits = S.notes.filter(lambda n: n.hit).length
            g.over(((((Math.round((hits / S.notes.length) * 100) + "% of the drops hit, best combo ") + S.best) + "  ·  ") + g.score) + " points")
    def _cb9be8_14(g):
        c = g.c
        S = g.S
        if not S.notes:
            S.notes = []
            S.T = 0
            S.flash = [0, 0, 0, 0]
            S.j = ["", 0]
            S.combo = 0
            S.cd = 0
        c.fillStyle = "#f4fcfe"
        c.fillRect(0, 0, W, H)
        dots(g)
        cfor let l = 0; l < 4; l += 1:
            const x = BX0 + (l * BLW)
            const gr = c.createLinearGradient(0, 0, 0, H)
            gr.addColorStop(0, "rgba(249,115,22,.05)" if (l % 2) else "rgba(6,182,212,.05)")
            gr.addColorStop(1, "rgba(249,115,22,.2)" if (l % 2) else "rgba(6,182,212,.22)")
            c.fillStyle = gr
            c.fillRect(x, 0, BLW, H)
            c.strokeStyle = "rgba(6,182,212,.25)"
            c.lineWidth = 2
            c.strokeRect(x, 0, BLW, H)
            if S.flash[l] > 0:
                c.fillStyle = ("rgba(255,255,255," + (S.flash[l] * 3)) + ")"
                c.fillRect(x, HITY - 60, BLW, 120)
        c.fillStyle = "#0891b2"
        c.fillRect(BX0, HITY - 3, BLW * 4, 6)
        cfor let l = 0; l < 4; l += 1:
            const x = (BX0 + (l * BLW)) + (BLW / 2)
            c.strokeStyle = "#f97316" if (l % 2) else "#22d3ee"
            c.lineWidth = 6
            c.beginPath()
            c.arc(x, HITY, 36, 0, 7)
            c.stroke()
            c.fillStyle = "#64748b"
            c.font = g.font(700, 20)
            c.textAlign = "center"
            c.fillText("DFJK"[l], x, HITY + 70)
        sp = (HITY + 40) / FALL
        @arrow
        def _cb9be8_15(n):
            if n.hit:
                return
            y = HITY - ((n.t - S.T) * sp)
            if (y < (-40)) or (y > (H + 40)):
                return
            const x = (BX0 + (n.lane * BLW)) + (BLW / 2)
            col = "#f97316" if (n.lane % 2) else "#22d3ee"
            c.globalAlpha = 0.3 if n.miss else 1
            c.fillStyle = col
            c.beginPath()
            c.moveTo(x, y - 34)
            c.bezierCurveTo(x + 32, y - 4, x + 28, y + 26, x, y + 26)
            c.bezierCurveTo(x - 28, y + 26, x - 32, y - 4, x, y - 34)
            c.fill()
            c.fillStyle = "rgba(255,255,255,.6)"
            c.beginPath()
            c.ellipse(x - 9, y - 2, 5, 10, 0.3, 0, 7)
            c.fill()
            c.globalAlpha = 1
        S.notes.forEach(_cb9be8_15)
        stat(g, "POINTS", g.score or 0, 110, 36)
        c.textAlign = "right"
        c.fillStyle = "#f97316"
        c.font = g.font(700, 22)
        if S.combo > 1:
            c.fillText("Combo x" + S.combo, W - 24, 60)
        if S.j[1] > 0:
            c.globalAlpha = clamp(S.j[1] * 3, 0, 1)
            c.textAlign = "center"
            c.font = g.font(700, 34)
            c.fillStyle = "#94a3b8" if (S.j[0] == "Miss") else "#f97316"
            c.fillText(S.j[0], W / 2, 250)
            c.globalAlpha = 1
        if S.cd > 0:
            c.textAlign = "center"
            c.font = g.font(700, 90)
            c.fillStyle = "#fff"
            c.strokeStyle = "#0891b2"
            c.lineWidth = 9
            c.lineJoin = "round"
            c.strokeText(String(Math.ceil(S.cd)), W / 2, 300)
            c.fillText(String(Math.ceil(S.cd)), W / 2, 300)
    return window.GameKit.run({"title": ["Splash", "Beats"], "sub": "Hit each drop as it lands on the line, in time with the beat!", "bestKey": "vida_beats_best", "unit": " points", "onClose": onClose, "help": ["Press D F J K (or the arrow keys) when a drop reaches the line  ·  or click the lane", "Perfect timing is worth the most  ·  keep the combo going for bonus points"], "start": _cb9be8_9, "key": _cb9be8_10, "down": _cb9be8_11, "update": _cb9be8_12, "draw": _cb9be8_14})
window.GameKit.beats = _cb9be8_8
