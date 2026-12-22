# radix: js wrap
# Pool Volleyball: a top-down rally game for when you need a break. You swim around the bottom half of a pool seen from above, bump the ball over the net,
# and your pool buddy on the other side bumps it back. The ball has a height (it grows as it rises and its shadow stays on the water), every bump adds to the rally.
# Move with the mouse or the arrow keys (or WASD), bump with a click, Space or E. Let the ball splash on your side and you lose a float.
js("'use strict'")
W = 960
H = 540
POOL = {"x": 160, "y": 26, "w": 640, "h": 488}
NETY = POOL.y + (POOL.h / 2)
BR = 21
GZ = 1250
NET_H = 62
LIVES = 3
REACH = 74
let root
let cv
let c
raf = 0
last = 0
openFlag = False
audio = None
muted = False
K = 1
ro = None
keys = {}
mouse = None
S = {"mode": "title", "lives": LIVES, "points": 0, "rally": 0, "best": 0, "ball": None, "me": None, "ai": None, "parts": [], "msg": "", "msgT": 0, "wait": 0, "t": 0, "shake": 0}
try:
    S.best = (+localStorage.getItem("vida_volley_best")) or 0
except Exception as e:
    pass
rnd = lambda a, b: a + (Math.random() * (b - a))
clamp = lambda v, a, b: Math.max(a, Math.min(b, v))
L = POOL.x + 44
R = (POOL.x + POOL.w) - 44
TOP = POOL.y + 40
BOT = (POOL.y + POOL.h) - 40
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
def reset():
    S.lives = LIVES
    S.points = 0
    S.rally = 0
    S.parts = []
    S.me = {"x": (L + R) / 2, "y": BOT - 60, "swing": 0, "cool": 0}
    S.ai = {"x": (L + R) / 2, "y": TOP + 70, "swing": 0, "cool": 0}
    serve()
def serve():
    S.ball = {"x": S.me.x, "y": S.me.y - 70, "z": 150, "vx": 0, "vy": 0, "vz": 0, "a": 0, "spin": 0}
    S.mode = "serve"
    S.rally = 0
    say("Ready? Press Space or click to serve", 600)
def burst(x, y, n, cols, sp):
    cfor let i = 0; i < n; i += 1:
        const a = rnd(0, Math.PI * 2)
        const v = rnd(40, sp or 280)
        S.parts.push({"x": x, "y": y, "vx": Math.cos(a) * v, "vy": ((Math.sin(a) * v) * 0.7) - rnd(40, 160), "life": rnd(0.5, 1), "c": cols[i % cols.length], "r": rnd(2.2, 5.5)})
def say(t, s):
    S.msg = t
    S.msgT = s or 1.1
# a bump sends the ball up and toward the other half of the pool
def bumpBall(who):
    b = S.ball
    p = S.me if (who == "me") else S.ai
    serving = S.mode == "serve"
    vz = rnd(720, 780) if serving else rnd(560, 640)
    t = (2 * vz) / GZ
    let tx
    let ty
    if who == "me":
        tx = clamp((S.ai.x + rnd(-90, 90)) + ((b.x - p.x) * 1.6), L, R)
        ty = clamp(S.ai.y + rnd(-70, 60), TOP, NETY - 60)
    else:
        tx = clamp(S.me.x + rnd(-110, 110), L, R)
        ty = clamp(S.me.y + rnd(-90, 70), NETY + 60, BOT)
        const miss = Math.min(0.34, 0.03 + (S.rally * 0.012))
        if Math.random() < miss:
            tx = clamp(S.me.x + (((-1) if (Math.random() < 0.5) else 1) * rnd(190, 280)), L, R)
    b.vz = vz
    b.vx = (tx - b.x) / t
    b.vy = (ty - b.y) / t
    b.spin = b.vx / 50
    p.swing = 0.3
    p.cool = 0.25
    S.rally += 1
    S.shake = 0.05
    tone((520 + (Math.min(S.rally, 20) * 18)) if (who == "me") else 400, 0.14, "triangle")
    burst(b.x, b.y - (b.z * 0.7), 6, ["#ffffff", "#22d3ee", "#f97316"], 160)
    if S.rally and ((S.rally % 10) == 0):
        say(["Nice rally!", "Splashtastic!", "On fire!", "Poolside legend!"][Math.min(3, (S.rally / 10) - 1)], 1.6)
        tone(880, 0.3, "sine", 0.08)
        burst(W / 2, H / 2, 34, ["#22d3ee", "#f97316", "#ffffff"], 380)
    if S.mode == "serve":
        S.mode = "play"
        S.msgT = 0
def point(mineSide):
    b = S.ball
    burst(b.x, b.y, 26, ["#a5f3fc", "#ffffff", "#22d3ee"], 360)
    tone(180, 0.35, "sawtooth", 0.05)
    S.shake = 0.16
    if mineSide:
        S.lives -= 1
        say("Splash! One float less" if (S.lives > 0) else "All floats popped", 1.4)
    else:
        S.points += 1
        say("Point for you! +1", 1.3)
        tone(760, 0.2, "sine", 0.08)
        burst(S.ai.x, S.ai.y, 20, ["#f97316", "#ffffff", "#22d3ee"], 340)
    b.vx = b.vy = b.vz = 0
    b.z = 0
    S.wait = 1.2
    S.mode = "down"
def step(dt):
    S.t += dt
    S.msgT = Math.max(0, S.msgT - dt)
    S.shake = Math.max(0, S.shake - dt)
    me = S.me
    ai = S.ai
    b = S.ball
    tx = me.x
    ty = me.y
    if mouse:
        tx = mouse.x
        ty = mouse.y
    if keys.ArrowLeft or keys.a:
        tx = me.x - ((500 * dt) * 4)
        mouse = None
    if keys.ArrowRight or keys.d:
        tx = me.x + ((500 * dt) * 4)
        mouse = None
    if keys.ArrowUp or keys.w:
        ty = me.y - ((500 * dt) * 4)
        mouse = None
    if keys.ArrowDown or keys.s:
        ty = me.y + ((500 * dt) * 4)
        mouse = None
    tx = clamp(tx, L, R)
    ty = clamp(ty, NETY + 46, BOT)
    dx = tx - me.x
    dy = ty - me.y
    d = Math.hypot(dx, dy) or 1
    sp = Math.min(d, 640 * dt)
    me.x += (dx / d) * sp
    me.y += (dy / d) * sp
    @arrow
    def _cbrmqe_1(p):
        p.swing = Math.max(0, p.swing - dt)
        p.cool = Math.max(0, p.cool - dt)
    [me, ai].forEach(_cbrmqe_1)
    if S.mode == "down":
        S.wait -= dt
        if S.wait <= 0:
            if S.lives <= 0:
                S.mode = "over"
                if S.points > S.best:
                    S.best = S.points
                    try:
                        localStorage.setItem("vida_volley_best", S.best)
                    except Exception as e:
                        pass
            else:
                serve()
    if (S.mode == "play") or (S.mode == "serve"):
        if S.mode == "serve":
            b.x = me.x
            b.y = me.y - 34
            b.z = 105 + (Math.sin(S.t * 4) * 5)
            b.vx = b.vy = b.vz = 0
            b.a += dt
        else:
            b.vz -= GZ * dt
            b.x += b.vx * dt
            b.y += b.vy * dt
            b.z += b.vz * dt
            b.a += b.spin * dt
        if b.x < (POOL.x + BR):
            b.x = POOL.x + BR
            b.vx = Math.abs(b.vx) * 0.7
        if b.x > ((POOL.x + POOL.w) - BR):
            b.x = (POOL.x + POOL.w) - BR
            b.vx = (-Math.abs(b.vx)) * 0.7
        if b.y < (POOL.y + BR):
            b.y = POOL.y + BR
            b.vy = Math.abs(b.vy) * 0.7
        if b.y > ((POOL.y + POOL.h) - BR):
            b.y = (POOL.y + POOL.h) - BR
            b.vy = (-Math.abs(b.vy)) * 0.7
        # the net is a rope across the middle: low balls hit it and fall back
        if ((b.z < NET_H) and (Math.abs(b.y - NETY) < 14)) and (b.vy != 0):
            const side = Math.sign(b.vy)
            b.y = NETY - (side * 15)
            b.vy = (-b.vy) * 0.35
            b.vx *= 0.5
            tone(300, 0.08, "square", 0.04)
        # your bump: close enough in the pool and the ball not too high
        if ((S.mode != "down") and keys.bump) and (me.cool <= 0):
            keys.bump = False
            me.swing = 0.3
            me.cool = 0.22
            if ((Math.hypot(b.x - me.x, b.y - me.y) < REACH) and (b.z < 150)) and (b.y > (NETY - 10)):
                bumpBall("me")
        if S.mode == "play":
            # the buddy runs to where the ball will come down and bumps it back
            let lx = b.x
            let ly = b.y
            if b.y < (NETY + 30):
                const a = (-0.5) * GZ
                const bb = b.vz
                const cc = b.z - 18
                const disc = (bb * bb) - ((4 * a) * cc)
                if disc >= 0:
                    const tt = ((-bb) - Math.sqrt(disc)) / (2 * a)
                    if tt > 0:
                        lx = b.x + (b.vx * tt)
                        ly = b.y + (b.vy * tt)
            const gx = clamp(lx, L, R) if (b.y < (NETY + 40)) else ((L + R) / 2)
            const gy = clamp(ly, TOP, NETY - 50) if (b.y < (NETY + 40)) else (TOP + 80)
            const sp2 = Math.min(500, 300 + (S.rally * 9))
            const ex = gx - ai.x
            const ey = gy - ai.y
            const ed = Math.hypot(ex, ey) or 1
            const es = Math.min(ed, sp2 * dt)
            ai.x += (ex / ed) * es
            ai.y += (ey / ed) * es
            if ((((b.vz < 60) and (ai.cool <= 0)) and (b.y < (NETY - 6))) and (Math.hypot(b.x - ai.x, b.y - ai.y) < 64)) and (b.z < 140):
                bumpBall("ai")
        if (b.z <= 0) and (S.mode != "down"):
            b.z = 0
            if (S.mode == "serve") and (b.vz == 0):
                pass
            point(b.y > NETY)
    cfor let i = S.parts.length - 1; i >= 0; i -= 1:
        const p = S.parts[i]
        p.life -= dt
        p.vy += 500 * dt
        p.x += p.vx * dt
        p.y += p.vy * dt
        if p.life <= 0:
            S.parts.splice(i, 1)
# ---------- drawing (everything is drawn in a 960 x 540 space that is scaled up to the real pixels, so it stays sharp) ----------
font = lambda w, s: ((w + " ") + s) + "px \"Space Grotesk\", Inter, system-ui, sans-serif"
def deck():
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
    js(r"""[[76, 238, 48], [884, 446, 56]].forEach(([x, y, r]) => { c.fillStyle = 'rgba(15,23,42,.1)'; c.beginPath(); c.ellipse(x + 10, y + 12, r, r * 0.92, 0, 0, 7); c.fill(); for (let i = 0; i < 8; i++) { c.fillStyle = i % 2 ? '#ffffff' : '#f97316'; c.beginPath(); c.moveTo(x, y); c.arc(x, y, r, i * Math.PI / 4, (i + 1) * Math.PI / 4); c.closePath(); c.fill(); } c.fillStyle = '#0891b2'; c.beginPath(); c.arc(x, y, 6, 0, 7); c.fill(); });""")
    c.fillStyle = "#22d3ee"
    c.fillRect(48, 352, 76, 120)
    c.fillStyle = "#ffffff"
    cfor let i = 0; i < 6; i += 1:
        c.fillRect(48, 362 + (i * 20), 76, 7)
    c.fillStyle = "rgba(15,23,42,.08)"
    c.fillRect(124, 356, 6, 120)
def pool():
    js(r"""const { x, y, w, h } = POOL;""")
    declare x, y, w, h
    c.fillStyle = "rgba(15,23,42,.12)"
    rr(x - 4, y + 8, w + 8, h + 6, 26)
    c.fill()
    c.fillStyle = "#ffffff"
    rr(x - 16, y - 16, w + 32, h + 32, 30)
    c.fill()
    c.strokeStyle = "#cdeef5"
    c.lineWidth = 2
    rr(x - 16, y - 16, w + 32, h + 32, 30)
    c.stroke()
    wg = c.createRadialGradient(x + (w / 2), y + (h / 2), 40, x + (w / 2), y + (h / 2), h * 0.8)
    wg.addColorStop(0, "#4be0f4")
    wg.addColorStop(1, "#0fb4d4")
    c.fillStyle = wg
    rr(x, y, w, h, 18)
    c.fill()
    c.save()
    rr(x, y, w, h, 18)
    c.clip()
    c.strokeStyle = "rgba(255,255,255,.2)"
    c.lineWidth = 2
    cfor let k = 0; k < 9; k += 1:
        c.beginPath()
        cfor let i = 0; i <= w; i += 14:
            const yy = ((y + 30) + (k * 56)) + (Math.sin(((S.t * 1.3) + (i * 0.03)) + (k * 1.7)) * 7)
            c.lineTo(x + i, yy) if i else c.moveTo(x + i, yy)
        c.stroke()
    c.fillStyle = "rgba(255,255,255,.1)"
    cfor let k = 0; k < 26; k += 1:
        const px = x + ((k * 97) % w)
        const py = y + ((k * 61) % h)
        c.beginPath()
        c.arc(px + (Math.sin(S.t + k) * 8), py + (Math.cos((S.t * 0.8) + k) * 8), 14 + ((k % 4) * 6), 0, 7)
        c.fill()
    # lane ropes down both sides
    @arrow
    def _cbrmqe_2(lx):
        cfor let yy = y + 6; yy < ((y + h) - 6); yy += 14:
            c.fillStyle = "#f97316" if ((Math.floor(yy / 14) % 3) == 0) else "#ffffff"
            c.beginPath()
            c.arc(lx, yy, 5, 0, 7)
            c.fill()
    [x + 26, (x + w) - 26].forEach(_cbrmqe_2)
    # the court's middle line and the net
    c.restore()
def rr(x, y, w, h, r):
    c.beginPath()
    c.moveTo(x + r, y)
    c.arcTo(x + w, y, x + w, y + h, r)
    c.arcTo(x + w, y + h, x, y + h, r)
    c.arcTo(x, y + h, x, y, r)
    c.arcTo(x, y, x + w, y, r)
    c.closePath()
def net():
    x0 = POOL.x + 6
    x1 = (POOL.x + POOL.w) - 6
    c.fillStyle = "rgba(8,80,110,.25)"
    c.fillRect(x0, NETY + 3, x1 - x0, 9)
    c.strokeStyle = "rgba(255,255,255,.95)"
    c.lineWidth = 1.2
    cfor let x = x0; x <= x1; x += 10:
        c.beginPath()
        c.moveTo(x, NETY - 6)
        c.lineTo(x, NETY + 6)
        c.stroke()
    c.beginPath()
    c.moveTo(x0, NETY - 6)
    c.lineTo(x1, NETY - 6)
    c.moveTo(x0, NETY + 6)
    c.lineTo(x1, NETY + 6)
    c.moveTo(x0, NETY)
    c.lineTo(x1, NETY)
    c.stroke()
    c.fillStyle = "#f97316"
    c.lineWidth = 3
    c.strokeStyle = "#fff"
    @arrow
    def _cbrmqe_3(px):
        c.beginPath()
        c.arc(px, NETY, 11, 0, 7)
        c.fill()
        c.stroke()
        c.fillStyle = "#fff"
        c.beginPath()
        c.arc(px, NETY, 4, 0, 7)
        c.fill()
        c.fillStyle = "#f97316"
    [x0, x1].forEach(_cbrmqe_3)
# a swimmer seen from above: a float ring, a head in the middle and two hands that reach toward the net
def swimmer(p, mine):
    bob = Math.sin((S.t * 2.4) + (p.x * 0.02)) * 1.5
    dirY = (-1) if mine else 1
    c.save()
    c.translate(p.x, p.y + bob)
    c.fillStyle = "rgba(8,80,110,.28)"
    c.beginPath()
    c.ellipse(5, 8, 50, 44, 0, 0, 7)
    c.fill()
    cfor let i = 0; i < 10; i += 1:
        c.fillStyle = "#ffffff" if (i % 2) else "#f97316"
        c.beginPath()
        c.moveTo(0, 0)
        c.arc(0, 0, 44, ((i * Math.PI) / 5) - (Math.PI / 2), (((i + 1) * Math.PI) / 5) - (Math.PI / 2))
        c.closePath()
        c.fill()
    c.fillStyle = "#12c4e3"
    c.beginPath()
    c.arc(0, 0, 25, 0, 7)
    c.fill()
    c.strokeStyle = "rgba(255,255,255,.6)"
    c.lineWidth = 2
    c.beginPath()
    c.arc(0, 0, 44, 0, 7)
    c.stroke()
    reach = 58 if (p.swing > 0) else 34
    c.fillStyle = "#0891b2" if mine else "#ea580c"
    @arrow
    def _cbrmqe_4(s):
        c.beginPath()
        c.arc(s * 17, dirY * reach, 9 if (p.swing > 0) else 7.5, 0, 7)
        c.fill()
        c.strokeStyle = "#0891b2" if mine else "#ea580c"
        c.lineWidth = 6
        c.lineCap = "round"
        c.beginPath()
        c.moveTo(s * 11, dirY * 8)
        c.lineTo(s * 17, dirY * reach)
        c.stroke()
    [-1, 1].forEach(_cbrmqe_4)
    c.fillStyle = "#22d3ee" if mine else "#fb923c"
    c.beginPath()
    c.arc(0, 0, 19, 0, 7)
    c.fill()
    c.fillStyle = "rgba(255,255,255,.55)"
    c.beginPath()
    c.ellipse(-6, -7, 8, 5, -0.5, 0, 7)
    c.fill()
    c.fillStyle = "#0c2f3f"
    c.beginPath()
    c.arc(-7, dirY * (-9), 2.8, 0, 7)
    c.arc(7, dirY * (-9), 2.8, 0, 7)
    c.fill()
    c.strokeStyle = "#0c2f3f"
    c.lineWidth = 2.4
    c.beginPath()
    c.arc(0, dirY * (-3), 6, (0.2 * Math.PI) if (dirY < 0) else ((-0.8) * Math.PI), (0.8 * Math.PI) if (dirY < 0) else ((-0.2) * Math.PI))
    c.stroke()
    c.restore()
def ball(b):
    sx = b.x
    sy = b.y - (b.z * 0.62)
    sc = 1 + (b.z / 520)
    sh = clamp(1 - (b.z / 360), 0.35, 1)
    c.fillStyle = ("rgba(6,80,110," + (0.34 * sh)) + ")"
    c.beginPath()
    c.ellipse(b.x + (b.z * 0.08), b.y + 4, (BR * 1.05) * sh, (BR * 0.8) * sh, 0, 0, 7)
    c.fill()
    c.save()
    c.translate(sx, sy)
    c.scale(sc, sc)
    c.rotate(b.a)
    c.beginPath()
    c.arc(0, 0, BR, 0, 7)
    c.clip()
    c.fillStyle = "#fff"
    c.fillRect(-BR, -BR, 2 * BR, 2 * BR)
    c.lineWidth = 7
    c.strokeStyle = "#22d3ee"
    c.beginPath()
    c.arc((-BR) * 1.2, 0, BR * 1.3, -1.1, 1.1)
    c.stroke()
    c.strokeStyle = "#f97316"
    c.beginPath()
    c.arc(BR * 1.2, 0, BR * 1.3, Math.PI - 1.1, Math.PI + 1.1)
    c.stroke()
    c.strokeStyle = "#06b6d4"
    c.lineWidth = 6
    c.beginPath()
    c.moveTo(-BR, (-BR) * 0.9)
    c.quadraticCurveTo(0, (-BR) * 0.2, BR, (-BR) * 0.9)
    c.stroke()
    c.strokeStyle = "#fb923c"
    c.beginPath()
    c.moveTo(-BR, BR * 0.9)
    c.quadraticCurveTo(0, BR * 0.2, BR, BR * 0.9)
    c.stroke()
    c.restore()
    c.save()
    c.translate(sx, sy)
    c.scale(sc, sc)
    c.strokeStyle = "rgba(15,23,42,.35)"
    c.lineWidth = 1.4
    c.beginPath()
    c.arc(0, 0, BR, 0, 7)
    c.stroke()
    c.fillStyle = "rgba(255,255,255,.75)"
    c.beginPath()
    c.ellipse(-7, -9, 6, 3.5, -0.6, 0, 7)
    c.fill()
    c.restore()
def draw():
    c.setTransform(K, 0, 0, K, 0, 0)
    c.clearRect(0, 0, W, H)
    c.save()
    if S.shake > 0:
        c.translate(rnd(-2.5, 2.5), rnd(-2.5, 2.5))
    deck()
    pool()
    net()
    swimmer(S.ai, False)
    swimmer(S.me, True)
    if S.ball and (S.mode != "title"):
        ball(S.ball)
    @arrow
    def _cbrmqe_5(p):
        c.globalAlpha = clamp(p.life * 2, 0, 1)
        c.fillStyle = p.c
        c.beginPath()
        c.arc(p.x, p.y, p.r, 0, 7)
        c.fill()
    S.parts.forEach(_cbrmqe_5)
    c.globalAlpha = 1
    c.restore()
    # HUD
    c.textAlign = "left"
    c.fillStyle = "#0c2f3f"
    c.font = font(700, 14)
    c.fillText("POINTS", 78, 52)
    c.font = font(700, 34)
    c.fillText(String(S.points), 78, 86)
    c.textAlign = "center"
    c.fillStyle = "#0891b2"
    c.font = font(700, 14)
    c.fillText("RALLY", W - 80, 52)
    c.fillStyle = "#f97316"
    c.font = font(700, 40)
    c.fillText(String(S.rally), W - 80, 90)
    c.textAlign = "center"
    c.fillStyle = "#334155"
    c.font = font(700, 14)
    c.fillText("BEST " + S.best, W - 80, 118)
    cfor let i = 0; i < LIVES; i += 1:
        const x = 90 + (i * 30)
        const on = i < S.lives
        c.fillStyle = "#f97316" if on else "rgba(148,163,184,.4)"
        c.beginPath()
        c.arc(x, 112, 10, 0, 7)
        c.fill()
        c.fillStyle = "#fff" if on else "rgba(255,255,255,.6)"
        c.beginPath()
        c.arc(x, 112, 4, 0, 7)
        c.fill()
    if ((S.msgT > 0) and (S.mode != "title")) and (S.mode != "over"):
        c.globalAlpha = clamp(S.msgT * 2, 0, 1)
        c.textAlign = "center"
        c.font = font(700, 30)
        c.fillStyle = "#ffffff"
        c.strokeStyle = "#0891b2"
        c.lineWidth = 7
        c.lineJoin = "round"
        c.strokeText(S.msg, W / 2, NETY - 40)
        c.fillText(S.msg, W / 2, NETY - 40)
        c.globalAlpha = 1
    if (S.mode == "title") or (S.mode == "over"):
        c.fillStyle = "rgba(255,255,255,.8)"
        c.fillRect(0, 0, W, H)
        c.textAlign = "left"
        c.font = font(700, 62)
        const a = "Pool "
        const b2 = "Volleyball"
        const wa = c.measureText(a).width
        const wb = c.measureText(b2).width
        const x0 = (W / 2) - ((wa + wb) / 2)
        # measured, so the two words never overlap
        c.fillStyle = "#06b6d4"
        c.fillText(a, x0, 190)
        c.fillStyle = "#f97316"
        c.fillText(b2, x0 + wa, 190)
        c.textAlign = "center"
        c.fillStyle = "#334155"
        c.font = "500 18px Inter, system-ui, sans-serif"
        if S.mode == "over":
            c.font = font(700, 27)
            c.fillStyle = "#0c2f3f"
            c.fillText(("Your floats popped! Points: " + S.points) + ("  (a new best!)" if (S.points and (S.points >= S.best)) else ""), W / 2, 244)
            c.font = "500 18px Inter, system-ui, sans-serif"
            c.fillStyle = "#334155"
        else:
            c.fillText("Keep the volleyball up with your pool buddy. Every bump adds to the rally!", W / 2, 244)
        c.fillText("Swim with the mouse or the arrow keys  ·  Bump with a click, Space or E  ·  Esc closes", W / 2, 278)
        const bx = (W / 2) - 120
        const by = 318
        const g = c.createLinearGradient(bx, by, bx + 240, by)
        g.addColorStop(0, "#f97316")
        g.addColorStop(1, "#ea580c")
        c.fillStyle = g
        rr(bx, by, 240, 58, 18)
        c.fill()
        c.fillStyle = "#fff"
        c.font = font(700, 22)
        c.fillText("Play again" if (S.mode == "over") else "Play", W / 2, by + 37)
        c.fillStyle = "#64748b"
        c.font = "600 15px Inter, system-ui, sans-serif"
        c.fillText("Best: " + S.best, W / 2, 410)
def loop(now):
    raf = requestAnimationFrame(loop)
    dt = Math.min(0.033, ((now - last) / 1000) or 0.016)
    last = now
    if (S.mode != "title") and (S.mode != "over"):
        step(dt)
    else:
        S.t += dt
        cfor let i = S.parts.length - 1; i >= 0; i -= 1:
            const p = S.parts[i]
            p.life -= dt
            p.vy += 500 * dt
            p.x += p.vx * dt
            p.y += p.vy * dt
            if p.life <= 0:
                S.parts.splice(i, 1)
    draw()
# ---------- sharp on any screen: the canvas has as many pixels as the screen shows ----------
def resize():
    if not cv:
        return
    r = cv.getBoundingClientRect()
    dpr = Math.min(3, window.devicePixelRatio or 1)
    w = Math.max(320, Math.round(r.width * dpr))
    if cv.width != w:
        cv.width = w
        cv.height = Math.round((w * 9) / 16)
    K = cv.width / W
def start():
    reset()
def onKey(e):
    if not openFlag:
        return
    e.stopImmediatePropagation()
    k = e.key.toLowerCase() if (e.key.length == 1) else e.key
    if e.type == "keydown":
        if k == "Escape":
            close()
            return
        if (S.mode == "title") or (S.mode == "over"):
            if (k == " ") or (k == "Enter"):
                start()
                e.preventDefault()
            return
        if (k == " ") or (k == "e"):
            keys.bump = True
            e.preventDefault()
        if regex("^(ArrowLeft|ArrowRight|ArrowUp|ArrowDown|a|d|w|s)$", "").test(k):
            keys[k] = True
            e.preventDefault()
        if k == "m":
            muted = not muted
    else:
        keys[k] = False
def pos(e):
    r = cv.getBoundingClientRect()
    p = e.touches[0] if e.touches else e
    return {"x": ((p.clientX - r.left) / r.width) * W, "y": ((p.clientY - r.top) / r.height) * H}
def open():
    if openFlag:
        return
    openFlag = True
    root = document.createElement("div")
    root.id = "volley"
    root.innerHTML = ((("<div class=\"vwrap\"><canvas id=\"vcv\"></canvas><button class=\"ib vclose\" title=\"Close (Esc)\" aria-label=\"Close\">" + window.Vida.icon("x")) + "</button><button class=\"ib vmute\" title=\"Sound on or off (M)\" aria-label=\"Sound\">") + window.Vida.icon("vol")) + "</button></div>"
    document.body.appendChild(root)
    cv = root.querySelector("#vcv")
    c = cv.getContext("2d")
    root.querySelector(".vclose").onclick = close
    @arrow
    def _cbrmqe_6():
        muted = not muted
        root.querySelector(".vmute").innerHTML = window.Vida.icon("mute" if muted else "vol")
    root.querySelector(".vmute").onclick = _cbrmqe_6
    @arrow
    def _cbrmqe_7(e):
        if e.target == root:
            close()
    root.addEventListener("pointerdown", _cbrmqe_7)
    @arrow
    def _cbrmqe_8(e):
        mouse = pos(e)
    cv.addEventListener("pointermove", _cbrmqe_8)
    @arrow
    def _cbrmqe_9(e):
        p = pos(e)
        if (S.mode == "title") or (S.mode == "over"):
            if (((p.x > ((W / 2) - 130)) and (p.x < ((W / 2) + 130))) and (p.y > 310)) and (p.y < 390):
                start()
            return
        mouse = p
        keys.bump = True
    cv.addEventListener("pointerdown", _cbrmqe_9)
    document.addEventListener("keydown", onKey, True)
    document.addEventListener("keyup", onKey, True)
    window.addEventListener("resize", resize)
    if window.ResizeObserver:
        ro = new ResizeObserver(resize)
        ro.observe(cv)
    resize()
    if window.VidaBg:
        VidaBg.paused = True
    reset()
    S.mode = "title"
    S.msgT = 0
    last = performance.now()
    raf = requestAnimationFrame(loop)
def close():
    if not openFlag:
        return
    openFlag = False
    cancelAnimationFrame(raf)
    document.removeEventListener("keydown", onKey, True)
    document.removeEventListener("keyup", onKey, True)
    window.removeEventListener("resize", resize)
    if ro:
        ro.disconnect()
        ro = None
    root.remove()
    @arrow
    def _cbrmqe_10(k):
        keys[k] = False
    Object.keys(keys).forEach(_cbrmqe_10)
    mouse = None
    if window.VidaBg:
        VidaBg.paused = False
    if window.VidaGames:
        VidaGames.back()
js(r"""window.VidaVolley = { open, close, state: S, get isOpen() { return openFlag; } };""")
