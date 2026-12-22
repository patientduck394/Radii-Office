# radix: js wrap
# Vida games, part 3: Poolside Dodgeball. A pool seen from above. Three players on the far side throw floating dodgeballs at you. Swim out of the way (mouse or WASD or arrows), pick up balls that
# drift loose on your side by swimming over them, and throw them back with a click or Space to knock the other team out. Three hits and you are out.
js("'use strict'")
POOL = {"x": 160, "y": 26, "w": 640, "h": 488}
MID = POOL.y + (POOL.h / 2)
L = POOL.x + 36
R = (POOL.x + POOL.w) - 36
BR = 17
PR = 26
rr = lambda n, a, b: Math.max(a, Math.min(b, n))
def ballAt(S, x, y, vx, vy, hostile):
    S.balls.push({"x": x, "y": y, "vx": vx, "vy": vy, "hostile": hostile, "bounce": 0, "a": Math.random() * 6, "h": 0})
@arrow
def _cb99sk_11(onClose):
    def _cb99sk_12(g):
        g.S = {"me": {"x": (L + R) / 2, "y": (POOL.y + POOL.h) - 90, "hold": 1, "inv": 0, "lives": 3, "face": -1}, "foes": [0, 1, 2].map(lambda i: {"x": (L + 80) + (i * (((R - L) - 160) / 2)), "y": POOL.y + 80, "dir": 1 if (i % 2) else (-1), "sp": 70 + (i * 20), "throwT": 1.4 + (i * 0.7), "out": 0, "hold": 1, "wob": i * 2}), "balls": [], "level": 1, "hits": 0}
        S = g.S
        ballAt(S, S.me.x + 90, S.me.y - 40, 0, 0, False)
        ballAt(S, S.me.x - 110, S.me.y - 70, 0, 0, False)
        g.say("Dodge! Grab loose balls and throw them back", 2.2)
    def _cb99sk_13(g):
        g.throwNow = True
    def _cb99sk_14(g, k, down):
        if down and (k == " "):
            g.throwNow = True
    def _cb99sk_15(g, dt):
        S = g.S
        me = S.me
        m = g.mouse
        S.level = 1 + Math.floor(S.hits / 4)
        me.inv = Math.max(0, me.inv - dt)
        tx = me.x
        ty = me.y
        if m and (not (((((((g.keys.ArrowLeft or g.keys.ArrowRight) or g.keys.ArrowUp) or g.keys.ArrowDown) or g.keys.a) or g.keys.d) or g.keys.w) or g.keys.s)):
            tx = m.x
            ty = m.y
        if g.keys.ArrowLeft or g.keys.a:
            tx = me.x - 400
        if g.keys.ArrowRight or g.keys.d:
            tx = me.x + 400
        if g.keys.ArrowUp or g.keys.w:
            ty = me.y - 400
        if g.keys.ArrowDown or g.keys.s:
            ty = me.y + 400
        tx = rr(tx, L, R)
        ty = rr(ty, MID + 36, (POOL.y + POOL.h) - 34)
        dx = tx - me.x
        dy = ty - me.y
        d = Math.hypot(dx, dy) or 1
        const sp = Math.min(d, 430 * dt)
        me.x += (dx / d) * sp
        me.y += (dy / d) * sp
        if m:
            me.face = Math.atan2(m.y - me.y, m.x - me.x)
        @arrow
        def _cb99sk_16(f, i):
            f.wob += dt
            if f.out > 0:
                f.out -= dt
                if f.out <= 0:
                    f.hold = 1
                    f.x = rr(f.x, L, R)
                return
            f.x += ((f.dir * f.sp) * dt) * (1 + (S.level * 0.08))
            if f.x < (L + 20):
                f.x = L + 20
                f.dir = 1
            if f.x > (R - 20):
                f.x = R - 20
                f.dir = -1
            f.y = (POOL.y + 80) + (Math.sin(f.wob * 1.3) * 34)
            f.throwT -= dt
            if (f.throwT <= 0) and f.hold:
                const lead = 0.25 + (Math.random() * 0.2)
                const ax = me.x + (((me.x - (S.px or me.x)) * lead) * 8)
                const ay = me.y
                const ddx = ax - f.x
                const ddy = ay - f.y
                const dd = Math.hypot(ddx, ddy) or 1
                const spd = (330 + (S.level * 24)) + (Math.random() * 40)
                ballAt(S, f.x, f.y + 20, (ddx / dd) * spd, (ddy / dd) * spd, True)
                f.hold = 0
                f.throwT = rr(2.1 - (S.level * 0.12), 0.8, 3) + (Math.random() * 0.8)
                g.tone(300, 0.12, "triangle", 0.04)
                @arrow
                def _cb99sk_17():
                    f.hold = 1
                setTimeout(_cb99sk_17, 450)
        S.foes.forEach(_cb99sk_16)
        S.px = me.x
        if g.throwNow:
            g.throwNow = False
            if (me.hold > 0) and m:
                const ddx = m.x - me.x
                const ddy = m.y - me.y
                const dd = Math.hypot(ddx, ddy) or 1
                ballAt(S, me.x + ((ddx / dd) * 30), me.y + ((ddy / dd) * 30), (ddx / dd) * 700, (ddy / dd) * 700, False)
                S.balls[S.balls.length - 1].mine = True
                me.hold = 0
                g.tone(520, 0.1, "triangle", 0.06)
            else:
                g.tone(160, 0.08, "square", 0.03)
        cfor let i = S.balls.length - 1; i >= 0; i -= 1:
            const b = S.balls[i]
            b.x += b.vx * dt
            b.y += b.vy * dt
            b.a += ((b.vx + b.vy) * dt) * 0.01
            b.h += dt
            if b.x < (POOL.x + BR):
                b.x = POOL.x + BR
                b.vx = Math.abs(b.vx) * 0.8
                b.bounce += 1
            if b.x > ((POOL.x + POOL.w) - BR):
                b.x = (POOL.x + POOL.w) - BR
                b.vx = (-Math.abs(b.vx)) * 0.8
                b.bounce += 1
            if b.y < (POOL.y + BR):
                b.y = POOL.y + BR
                b.vy = Math.abs(b.vy) * 0.8
                b.bounce += 1
            if b.y > ((POOL.y + POOL.h) - BR):
                b.y = (POOL.y + POOL.h) - BR
                b.vy = (-Math.abs(b.vy)) * 0.8
                b.bounce += 1
            const sp = Math.hypot(b.vx, b.vy)
            if (b.bounce >= 2) or (sp < 90):
                const f = Math.pow(0.35, dt)
                b.vx *= f
                b.vy *= f
                if sp < 60:
                    b.hostile = False
                    b.mine = False
            if (b.hostile and (me.inv <= 0)) and (Math.hypot(b.x - me.x, b.y - me.y) < ((BR + PR) - 4)):
                me.lives -= 1
                me.inv = 1.4
                g.shake = 0.22
                g.tone(170, 0.35, "sawtooth", 0.06)
                g.burst(me.x, me.y, 18, ["#fff", "#22d3ee", "#f97316"], 300)
                b.hostile = False
                b.vx *= 0.3
                b.vy *= 0.3
                g.say("Ouch!" if (me.lives > 0) else "Out!", 1)
                if me.lives <= 0:
                    g.over("You are out! Knockouts: " + g.score)
                    return
            if b.mine:
                @arrow
                def _cb99sk_18(f):
                    if (f.out <= 0) and (Math.hypot(b.x - f.x, b.y - f.y) < (BR + PR)):
                        f.out = 2.6
                        f.hold = 0
                        g.score += 1
                        S.hits += 1
                        b.mine = False
                        b.vx *= 0.3
                        b.vy *= 0.3
                        g.burst(f.x, f.y, 22, ["#f97316", "#fff", "#22d3ee"], 340)
                        g.tone(740, 0.2, "sine", 0.07)
                        g.say("Knocked out! +1", 0.9)
                S.foes.forEach(_cb99sk_18)
            if (((((not b.hostile) and (not b.mine)) and (me.hold <= 0)) and (sp < 140)) and (Math.hypot(b.x - me.x, b.y - me.y) < ((BR + PR) + 6))) and (b.y > (MID - 10)):
                me.hold = 1
                S.balls.splice(i, 1)
                g.tone(600, 0.08, "triangle", 0.05)
        loose = S.balls.filter(lambda b: ((not b.hostile) and (not b.mine)) and (b.y > MID)).length + (1 if (me.hold > 0) else 0)
        S.refill = (S.refill or 0) + dt
        if (loose < 2) and (S.refill > 3.5):
            S.refill = 0
            ballAt(S, rr(me.x + (((-1) if (Math.random() < 0.5) else 1) * 160), L, R), (POOL.y + POOL.h) - 30, 0, -110, False)
    def _cb99sk_19(g):
        c = g.c
        S = g.S
        W = g.W
        H = g.H
        t = g.t
        if not S.balls:
            S.balls = []
            S.foes = []
            S.me = {"x": 480, "y": 440, "hold": 1, "inv": 0, "lives": 3, "face": -1}
        c.fillStyle = "#ffffff"
        c.fillRect(0, 0, W, H)
        c.strokeStyle = "rgba(6,182,212,.1)"
        c.lineWidth = 1
        cfor let x = 0; x < W; x += 40:
            c.beginPath()
            c.moveTo(x + .5, 0)
            c.lineTo(x + .5, H)
            c.stroke()
        cfor let y = 0; y < H; y += 40:
            c.beginPath()
            c.moveTo(0, y + .5)
            c.lineTo(W, y + .5)
            c.stroke()
        js(r"""const { x, y, w, h } = POOL;""")
        declare x, y, w, h
        c.fillStyle = "rgba(15,23,42,.12)"
        g.rr(x - 4, y + 8, w + 8, h + 6, 26)
        c.fill()
        c.fillStyle = "#fff"
        g.rr(x - 16, y - 16, w + 32, h + 32, 30)
        c.fill()
        c.strokeStyle = "#cdeef5"
        c.lineWidth = 2
        g.rr(x - 16, y - 16, w + 32, h + 32, 30)
        c.stroke()
        wg = c.createRadialGradient(x + (w / 2), y + (h / 2), 40, x + (w / 2), y + (h / 2), h * 0.8)
        wg.addColorStop(0, "#4be0f4")
        wg.addColorStop(1, "#0fb4d4")
        c.fillStyle = wg
        g.rr(x, y, w, h, 18)
        c.fill()
        c.save()
        g.rr(x, y, w, h, 18)
        c.clip()
        c.strokeStyle = "rgba(255,255,255,.2)"
        c.lineWidth = 2
        cfor let k = 0; k < 9; k += 1:
            c.beginPath()
            cfor let i = 0; i <= w; i += 14:
                const yy = ((y + 30) + (k * 56)) + (Math.sin(((t * 1.3) + (i * 0.03)) + (k * 1.7)) * 7)
                c.lineTo(x + i, yy) if i else c.moveTo(x + i, yy)
            c.stroke()
        cfor let xx = x + 6; xx < ((x + w) - 4); xx += 14:
            c.fillStyle = "#f97316" if ((Math.floor(xx / 14) % 3) == 0) else "#fff"
            c.beginPath()
            c.arc(xx, MID, 5, 0, 7)
            c.fill()
        c.restore()
        @arrow
        def _cb99sk_20(f):
            c.save()
            c.translate(f.x, f.y)
            if f.out > 0:
                c.rotate(t * 8)
            c.globalAlpha = 0.55 if (f.out > 0) else 1
            c.fillStyle = "rgba(8,80,110,.28)"
            c.beginPath()
            c.ellipse(4, 8, 40, 38, 0, 0, 7)
            c.fill()
            cfor let i = 0; i < 8; i += 1:
                c.fillStyle = "#fff" if (i % 2) else "#0891b2"
                c.beginPath()
                c.moveTo(0, 0)
                c.arc(0, 0, 36, (i * Math.PI) / 4, ((i + 1) * Math.PI) / 4)
                c.closePath()
                c.fill()
            c.fillStyle = "#12c4e3"
            c.beginPath()
            c.arc(0, 0, 21, 0, 7)
            c.fill()
            c.fillStyle = "#fb923c"
            c.beginPath()
            c.arc(0, 0, 16, 0, 7)
            c.fill()
            c.fillStyle = "#0c2f3f"
            c.beginPath()
            c.arc(-6, 6, 2.6, 0, 7)
            c.arc(6, 6, 2.6, 0, 7)
            c.fill()
            c.restore()
        S.foes.forEach(_cb99sk_20)
        @arrow
        def _cb99sk_21(b):
            c.fillStyle = "rgba(6,80,110,.25)"
            c.beginPath()
            c.ellipse(b.x + 3, b.y + 5, BR * 0.95, BR * 0.7, 0, 0, 7)
            c.fill()
            c.save()
            c.translate(b.x, b.y + (Math.sin(b.h * 3) * (0 if b.hostile else 2)))
            c.rotate(b.a)
            c.fillStyle = "#f97316" if b.hostile else "#22d3ee"
            c.beginPath()
            c.arc(0, 0, BR, 0, 7)
            c.fill()
            c.strokeStyle = "#fff"
            c.lineWidth = 3.5
            c.beginPath()
            c.arc(0, 0, BR - 5, 0.2, 2.6)
            c.stroke()
            c.beginPath()
            c.moveTo((-BR) + 2, 0)
            c.lineTo(BR - 2, 0)
            c.stroke()
            c.restore()
            if b.hostile:
                c.strokeStyle = "rgba(249,115,22,.5)"
                c.lineWidth = 2
                c.beginPath()
                c.arc(b.x, b.y, (BR + 6) + (Math.sin(t * 14) * 2), 0, 7)
                c.stroke()
        S.balls.forEach(_cb99sk_21)
        me = S.me
        c.save()
        c.translate(me.x, me.y)
        c.globalAlpha = 0.45 if ((me.inv > 0) and (Math.floor(t * 12) % 2)) else 1
        c.fillStyle = "rgba(8,80,110,.28)"
        c.beginPath()
        c.ellipse(4, 8, 44, 40, 0, 0, 7)
        c.fill()
        cfor let i = 0; i < 10; i += 1:
            c.fillStyle = "#fff" if (i % 2) else "#f97316"
            c.beginPath()
            c.moveTo(0, 0)
            c.arc(0, 0, 40, (i * Math.PI) / 5, ((i + 1) * Math.PI) / 5)
            c.closePath()
            c.fill()
        c.fillStyle = "#12c4e3"
        c.beginPath()
        c.arc(0, 0, 23, 0, 7)
        c.fill()
        c.fillStyle = "#22d3ee"
        c.beginPath()
        c.arc(0, 0, 18, 0, 7)
        c.fill()
        c.fillStyle = "rgba(255,255,255,.55)"
        c.beginPath()
        c.ellipse(-6, -7, 7, 4.5, -0.5, 0, 7)
        c.fill()
        fx = Math.cos(me.face or (-1.5))
        fy = Math.sin(me.face or (-1.5))
        c.fillStyle = "#0c2f3f"
        c.beginPath()
        c.arc((fx * 8) - (fy * 7), (fy * 8) + (fx * 7), 2.6, 0, 7)
        c.arc((fx * 8) + (fy * 7), (fy * 8) - (fx * 7), 2.6, 0, 7)
        c.fill()
        if me.hold > 0:
            c.fillStyle = "#22d3ee"
            c.beginPath()
            c.arc(fx * 40, fy * 40, 14, 0, 7)
            c.fill()
            c.strokeStyle = "#fff"
            c.lineWidth = 3
            c.beginPath()
            c.arc(fx * 40, fy * 40, 9, 0.2, 2.6)
            c.stroke()
        c.restore()
        if g.mouse and (me.hold > 0):
            c.strokeStyle = "rgba(249,115,22,.5)"
            c.lineWidth = 2
            c.setLineDash([6, 8])
            c.beginPath()
            c.moveTo(me.x, me.y)
            c.lineTo(g.mouse.x, g.mouse.y)
            c.stroke()
            c.setLineDash([])
            c.beginPath()
            c.arc(g.mouse.x, g.mouse.y, 10, 0, 7)
            c.stroke()
        c.textAlign = "left"
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 14)
        c.fillText("KNOCKOUTS", 28, 52)
        c.font = g.font(700, 36)
        c.fillText(String(g.score or 0), 28, 90)
        c.textAlign = "right"
        c.fillStyle = "#0891b2"
        c.font = g.font(700, 14)
        c.fillText("LEVEL " + (S.level or 1), W - 28, 52)
        cfor let i = 0; i < 3; i += 1:
            const lx = (W - 40) - (i * 30)
            const on = i < (3 if (me.lives == None) else me.lives)
            c.fillStyle = "#f97316" if on else "rgba(148,163,184,.4)"
            c.beginPath()
            c.arc(lx, 78, 10, 0, 7)
            c.fill()
            c.fillStyle = "#fff" if on else "rgba(255,255,255,.6)"
            c.beginPath()
            c.arc(lx, 78, 4, 0, 7)
            c.fill()
    return window.GameKit.run({"title": ["Poolside", "Dodgeball"], "sub": "Dodge the throws, then throw the loose balls back!", "bestKey": "vida_dodge_best", "unit": " knockouts", "onClose": onClose, "help": ["Swim with the mouse or the arrow keys (or WASD)", "Swim over a floating ball to grab it  ·  click or Space throws toward the mouse"], "start": _cb99sk_12, "down": _cb99sk_13, "key": _cb99sk_14, "update": _cb99sk_15, "draw": _cb99sk_19})
window.GameKit.dodge = _cb99sk_11
