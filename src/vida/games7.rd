# radix: js wrap
# Vida games, part 12: the retro arcade inside Poolfight's Resting Room. Five tiny pixel games drawn on a 192 x 108 screen (the page scales it up, crisp):
# Pixel Snake, Pixel Invaders (a Space Invaders style shooter), Pixel Breakout, Pixel Runner (a platformer) and Pixel Pong.
# window.PoolRetro.make(kind) gives { title, help, score, over, update(dt, held, pressed), draw(ctx), reward() }.
# held = { left, right, up, down, fire } for keys held now; pressed = the same, for keys that went down since the last update.
js("'use strict'")
W = 192
H = 108
rnd = lambda a, b: a + (Math.random() * (b - a))
clamp = lambda v, a, b: Math.max(a, Math.min(b, v))
FONT = lambda n: ("bold " + n) + "px \"Courier New\", monospace"
@arrow
def _cbb8ct_1(c, s, x, y, col, size, align):
    c.fillStyle = col
    c.font = FONT(size or 8)
    c.textAlign = align or "left"
    c.textBaseline = "top"
    c.fillText(s, x, y)
text = _cbb8ct_1
@arrow
def _cbb8ct_2(c, rows, x, y, col):
    c.fillStyle = col
    cfor let r = 0; r < rows.length; r += 1:
        cfor let q = 0; q < rows[r].length; q += 1:
            if rows[r][q] == "X":
                c.fillRect(Math.round(x) + q, Math.round(y) + r, 1, 1)
sprite = _cbb8ct_2
@arrow
def _cbb8ct_3(c, x, y, w, h, col):
    c.fillStyle = col
    c.fillRect(Math.round(x), Math.round(y), w, h)
rect = _cbb8ct_3
@arrow
def _cbb8ct_4(c, S, extra):
    c.fillStyle = "rgba(2,6,23,.72)"
    c.fillRect(0, 34, W, 40)
    text(c, "GAME OVER", W / 2, 40, "#f97316", 12, "center")
    text(c, ("SCORE " + S.score) + (("  " + extra) if extra else ""), W / 2, 56, "#fff", 8, "center")
    text(c, "R: AGAIN    E: LEAVE", W / 2, 66, "#67e8f9", 7, "center")
overlay = _cbb8ct_4
# ---------- Pixel Snake ----------
def snake():
    S = {"title": "PIXEL SNAKE", "help": "Steer with the arrows or WASD. Eat the apples, never touch a wall or yourself!", "score": 0, "over": False}
    cols = 48
    rows = 24
    oy = 12
    body = [{"x": 10, "y": 12}, {"x": 9, "y": 12}, {"x": 8, "y": 12}]
    dir = {"x": 1, "y": 0}
    want = {"x": 1, "y": 0}
    t = 0
    step = 0.11
    apple = None
    blink = 0
    @arrow
    def _cbb8ct_5():
        cfor ; ; :
            const a = {"x": Math.floor(Math.random() * cols), "y": Math.floor(Math.random() * rows)}
            if not body.some(lambda b: (b.x == a.x) and (b.y == a.y)):
                return a
    place = _cbb8ct_5
    apple = place()
    @arrow
    def _cbb8ct_6(dt, h):
        blink += dt
        if S.over:
            return
        if h.left and (dir.x != 1):
            want = {"x": -1, "y": 0}
        elif h.right and (dir.x != (-1)):
            want = {"x": 1, "y": 0}
        elif h.up and (dir.y != 1):
            want = {"x": 0, "y": -1}
        elif h.down and (dir.y != (-1)):
            want = {"x": 0, "y": 1}
        t += dt
        while (t >= step) and (not S.over):
            t -= step
            dir = want
            const head = {"x": body[0].x + dir.x, "y": body[0].y + dir.y}
            if ((((head.x < 0) or (head.y < 0)) or (head.x >= cols)) or (head.y >= rows)) or body.some(lambda b, i: ((i < (body.length - 1)) and (b.x == head.x)) and (b.y == head.y)):
                S.over = True
                return
            body.unshift(head)
            if (head.x == apple.x) and (head.y == apple.y):
                S.score += 1
                apple = place()
                step = Math.max(0.05, step - 0.0022)
            else:
                body.pop()
    S.update = _cbb8ct_6
    @arrow
    def _cbb8ct_7(c):
        rect(c, 0, 0, W, H, "#0b1020")
        rect(c, 0, oy - 1, W, 1, "#334155")
        text(c, "SCORE " + S.score, 3, 2, "#e2e8f0", 7)
        cfor let y = 0; y < rows; y += 2:
            cfor let x = 1 if ((y / 2) % 2) else 0; x < cols; x += 2:
                rect(c, x * 4, oy + (y * 4), 4, 4, "#0f172a")
        rect(c, (apple.x * 4) + 1, (oy + (apple.y * 4)) + 1, 3, 3, "#ef4444")
        rect(c, (apple.x * 4) + 2, oy + (apple.y * 4), 1, 1, "#22c55e")
        rect(c, (apple.x * 4) + 1, (oy + (apple.y * 4)) + 1, 1, 1, "#fecaca")
        @arrow
        def _cbb8ct_8(b, i):
            rect(c, b.x * 4, oy + (b.y * 4), 4, 4, "#bbf7d0" if (i == 0) else ("#22c55e" if (i % 2) else "#16a34a"))
            if i == 0:
                rect(c, (b.x * 4) + (2 if (dir.x > 0) else 0), (oy + (b.y * 4)) + 1, 1, 1, "#0b1020")
                rect(c, (b.x * 4) + (2 if (dir.x > 0) else 0), (oy + (b.y * 4)) + 2, 1, 1, "#0b1020")
        body.forEach(_cbb8ct_8)
        if S.over:
            overlay(c, S)
    S.draw = _cbb8ct_7
    S.reward = lambda: Math.min(30, S.score)
    return S
# ---------- Pixel Invaders ----------
ALIEN = [["..X..X..", "...XX...", "..XXXX..", ".XXXXXX.", "XX.XX.XX", "XXXXXXXX", ".X....X.", "X......X"], ["..X..X..", "X..XX..X", "X.XXXX.X", "XXXXXXXX", ".XXXXXX.", "..XXXX..", "..X..X..", ".X....X."]]
SHIP = ["...XX...", "...XX...", ".XXXXXX.", "XXXXXXXX", "XXXXXXXX"]
def invaders():
    S = {"title": "PIXEL INVADERS", "help": "Move with the arrows, fire with Space. Stop the aliens before they land!", "score": 0, "over": False}
    ship = {"x": 96}
    bullets = []
    enemy = []
    aliens = []
    bunk = []
    dir = 1
    stepT = 0
    frame = 0
    lives = 3
    wave = 1
    cd = 0
    edt = 1
    hit = 0
    boom = []
    @arrow
    def _cbb8ct_9():
        aliens = []
        cfor let r = 0; r < 4; r += 1:
            cfor let q = 0; q < 8; q += 1:
                aliens.push({"x": 22 + (q * 16), "y": 14 + (r * 11), "r": r, "alive": True})
        dir = 1
        stepT = 0
    spawn = _cbb8ct_9
    @arrow
    def _cbb8ct_10():
        bunk = []
        cfor let b = 0; b < 4; b += 1:
            cfor let y = 0; y < 3; y += 1:
                cfor let x = 0; x < 8; x += 1:
                    if ((y == 2) and (x > 2)) and (x < 5):
                        continue
                    bunk.push({"x": (18 + (b * 46)) + (x * 2), "y": 80 + (y * 2)})
    bunkers = _cbb8ct_10
    spawn()
    bunkers()
    colOf = ["#f472b6", "#fb923c", "#22d3ee", "#4ade80"]
    @arrow
    def _cbb8ct_11(dt, h, p):
        hit = Math.max(0, hit - dt)
        js(r"""boom = boom.filter((b) => (b.t -= dt) > 0);""")
        if S.over:
            return
        ship.x = clamp(ship.x + ((((1 if h.right else 0) - (1 if h.left else 0)) * 74) * dt), 8, W - 8)
        cd -= dt
        if ((p.fire or h.fire) and (cd <= 0)) and (bullets.length < 2):
            bullets.push({"x": ship.x, "y": 94})
            cd = 0.32
        @arrow
        def _cbb8ct_12(b):
            b.y -= 150 * dt
        bullets.forEach(_cbb8ct_12)
        bullets = bullets.filter(lambda b: b.y > 8)
        for b in bullets:
            for a in aliens:
                if (((a.alive and (b.x > (a.x - 1))) and (b.x < (a.x + 9))) and (b.y > a.y)) and (b.y < (a.y + 8)):
                    a.alive = False
                    b.y = -10
                    S.score += [30, 20, 10, 10][a.r]
                    boom.push({"x": a.x, "y": a.y, "t": 0.25})
                    break
        for b in bullets:
            const i = bunk.findIndex(lambda q: (Math.abs((q.x + 1) - b.x) < 2) and (Math.abs((q.y + 1) - b.y) < 2.5))
            if i >= 0:
                bunk.splice(i, 1)
                b.y = -10
        alive = aliens.filter(lambda a: a.alive)
        if not alive.length:
            wave += 1
            S.score += 100
            spawn()
            bunkers()
            bullets = []
            enemy = []
            return
        stepT += dt
        interval = Math.max(0.06, (0.55 - ((32 - alive.length) * 0.015)) - (wave * 0.03))
        if stepT >= interval:
            stepT = 0
            frame ^= 1
            let edge = False
            @arrow
            def _cbb8ct_13(a):
                a.x += dir * 3
                if (a.x < 3) or (a.x > (W - 11)):
                    edge = True
            alive.forEach(_cbb8ct_13)
            if edge:
                dir = -dir
                @arrow
                def _cbb8ct_14(a):
                    a.y += 5
                    a.x += dir * 3
                alive.forEach(_cbb8ct_14)
        if alive.some(lambda a: (a.y + 8) >= 92):
            S.over = True
            return
        edt -= dt
        if edt <= 0:
            edt = rnd(0.45, 1.1) / (1 + (wave * 0.12))
            const low = {}
            @arrow
            def _cbb8ct_15(a):
                if (not low[a.x]) or (a.y > low[a.x].y):
                    low[a.x] = a
            alive.forEach(_cbb8ct_15)
            const keys = Object.keys(low)
            if keys.length:
                const a = low[keys[Math.floor(Math.random() * keys.length)]]
                enemy.push({"x": a.x + 4, "y": a.y + 8})
        @arrow
        def _cbb8ct_16(e):
            e.y += (55 + (wave * 4)) * dt
        enemy.forEach(_cbb8ct_16)
        enemy = enemy.filter(lambda e: e.y < H)
        for e in enemy:
            const i = bunk.findIndex(lambda q: (Math.abs((q.x + 1) - e.x) < 2) and (Math.abs((q.y + 1) - e.y) < 2.5))
            if i >= 0:
                bunk.splice(i, 1)
                e.y = H + 5
                continue
            if ((e.y > 94) and (Math.abs(e.x - ship.x) < 5)) and (hit <= 0):
                lives -= 1
                hit = 1
                e.y = H + 5
                boom.push({"x": ship.x - 4, "y": 93, "t": 0.4})
                if lives <= 0:
                    S.over = True
    S.update = _cbb8ct_11
    @arrow
    def _cbb8ct_17(c):
        rect(c, 0, 0, W, H, "#050816")
        cfor let i = 0; i < 40; i += 1:
            rect(c, (i * 53) % W, ((i * 31) % 90) + 10, 1, 1, "#1e293b" if (i % 3) else "#475569")
        text(c, "SCORE " + S.score, 3, 1, "#e2e8f0", 7)
        text(c, "WAVE " + wave, W / 2, 1, "#67e8f9", 7, "center")
        cfor let i = 0; i < lives; i += 1:
            sprite(c, SHIP, (W - 12) - (i * 10), 2, "#22d3ee")
        rect(c, 0, 10, W, 1, "#1e293b")
        @arrow
        def _cbb8ct_18(a):
            if a.alive:
                sprite(c, ALIEN[frame], a.x, a.y, colOf[a.r])
        aliens.forEach(_cbb8ct_18)
        bunk.forEach(lambda q: rect(c, q.x, q.y, 2, 2, "#4ade80"))
        bullets.forEach(lambda b: rect(c, b.x, b.y, 1, 4, "#fde047"))
        @arrow
        def _cbb8ct_19(e):
            rect(c, e.x, e.y, 1, 2, "#f43f5e")
            rect(c, e.x - 1, e.y + 2, 3, 1, "#f43f5e")
            rect(c, e.x, e.y + 3, 1, 2, "#fb7185")
        enemy.forEach(_cbb8ct_19)
        @arrow
        def _cbb8ct_20(b):
            rect(c, b.x + 2, b.y, 1, 8, "#fde047")
            rect(c, b.x, b.y + 3, 8, 1, "#fb923c")
            rect(c, b.x + 1, b.y + 1, 6, 6, "rgba(251,146,60,.6)")
        boom.forEach(_cbb8ct_20)
        if not ((hit > 0) and (Math.floor(hit * 12) % 2)):
            sprite(c, SHIP, ship.x - 4, 95, "#22d3ee")
        rect(c, 0, 103, W, 1, "#334155")
        if S.over:
            overlay(c, S, "WAVE " + wave)
    S.draw = _cbb8ct_17
    S.reward = lambda: Math.min(30, Math.floor(S.score / 40))
    return S
# ---------- Pixel Breakout ----------
def breakout():
    S = {"title": "PIXEL BREAKOUT", "help": "Move the paddle with the arrows. Space launches the ball. Break every brick!", "score": 0, "over": False}
    pad = {"x": 96, "w": 26}
    ball = {"x": 96, "y": 96, "vx": 0, "vy": 0, "stuck": True}
    bricks = []
    lives = 3
    level = 1
    cols = ["#f43f5e", "#fb923c", "#fde047", "#4ade80", "#22d3ee"]
    @arrow
    def _cbb8ct_21():
        bricks = []
        cfor let r = 0; r < 5; r += 1:
            cfor let q = 0; q < 12; q += 1:
                bricks.push({"x": 4 + (q * 15.5), "y": 16 + (r * 6), "alive": True, "r": r})
        ball = {"x": pad.x, "y": 96, "vx": 0, "vy": 0, "stuck": True}
    build = _cbb8ct_21
    build()
    @arrow
    def _cbb8ct_22(dt, h, p):
        if S.over:
            return
        pad.x = clamp(pad.x + ((((1 if h.right else 0) - (1 if h.left else 0)) * 120) * dt), pad.w / 2, W - (pad.w / 2))
        if ball.stuck:
            ball.x = pad.x
            ball.y = 96
            if p.fire or p.up:
                ball.stuck = False
                const a = rnd(-0.5, 0.5)
                ball.vx = Math.sin(a) * 84
                ball.vy = (-Math.cos(a)) * 84
            return
        sp = Math.hypot(ball.vx, ball.vy)
        steps = Math.ceil((sp * dt) / 1.5)
        cfor let s = 0; s < steps; s += 1:
            ball.x += (ball.vx * dt) / steps
            ball.y += (ball.vy * dt) / steps
            if ball.x < 2:
                ball.x = 2
                ball.vx = Math.abs(ball.vx)
            if ball.x > (W - 2):
                ball.x = W - 2
                ball.vx = -Math.abs(ball.vx)
            if ball.y < 12:
                ball.y = 12
                ball.vy = Math.abs(ball.vy)
            if (((ball.vy > 0) and (ball.y > 96)) and (ball.y < 100)) and (Math.abs(ball.x - pad.x) < ((pad.w / 2) + 2)):
                const off = (ball.x - pad.x) / (pad.w / 2)
                const a = off * 1.05
                const v = Math.min(150, sp + 2)
                ball.vx = Math.sin(a) * v
                ball.vy = (-Math.cos(a)) * v
                ball.y = 96
            for b in bricks:
                if (((b.alive and (ball.x > (b.x - 1))) and (ball.x < (b.x + 15))) and (ball.y > (b.y - 1))) and (ball.y < (b.y + 5)):
                    b.alive = False
                    S.score += (5 - b.r) * 10
                    const cx = ball.x - (b.x + 7)
                    const cy = ball.y - (b.y + 2.5)
                    if (Math.abs(cx) / 7.5) > (Math.abs(cy) / 3):
                        ball.vx = Math.abs(ball.vx) * (1 if (cx > 0) else (-1))
                    else:
                        ball.vy = Math.abs(ball.vy) * (1 if (cy > 0) else (-1))
                    break
        if ball.y > (H + 4):
            lives -= 1
            if lives <= 0:
                S.over = True
            else:
                ball = {"x": pad.x, "y": 96, "vx": 0, "vy": 0, "stuck": True}
        if not bricks.some(lambda b: b.alive):
            level += 1
            S.score += 50
            build()
    S.update = _cbb8ct_22
    @arrow
    def _cbb8ct_23(c):
        rect(c, 0, 0, W, H, "#0a0f24")
        text(c, "SCORE " + S.score, 3, 1, "#e2e8f0", 7)
        text(c, "LEVEL " + level, W / 2, 1, "#67e8f9", 7, "center")
        cfor let i = 0; i < lives; i += 1:
            rect(c, (W - 8) - (i * 7), 3, 5, 3, "#22d3ee")
        rect(c, 0, 10, W, 1, "#334155")
        @arrow
        def _cbb8ct_24(b):
            if b.alive:
                rect(c, b.x, b.y, 14, 5, cols[b.r])
                rect(c, b.x, b.y, 14, 1, "rgba(255,255,255,.4)")
        bricks.forEach(_cbb8ct_24)
        rect(c, pad.x - (pad.w / 2), 97, pad.w, 3, "#e2e8f0")
        rect(c, pad.x - (pad.w / 2), 99, pad.w, 1, "#22d3ee")
        rect(c, ball.x - 1, ball.y - 1, 3, 3, "#fde047")
        if ball.stuck and (not S.over):
            text(c, "PRESS SPACE", W / 2, 78, "#94a3b8", 7, "center")
        if S.over:
            overlay(c, S)
    S.draw = _cbb8ct_23
    S.reward = lambda: Math.min(30, Math.floor(S.score / 25))
    return S
# ---------- Pixel Runner (a platformer) ----------
def runner():
    S = {"title": "PIXEL RUNNER", "help": "Space or Up jumps (hold for a higher jump). Run, collect the coins, never fall!", "score": 0, "over": False}
    cam = 0
    speed = 46
    px = 50
    py = 60
    vy = 0
    ground = False
    coyote = 0
    coins = 0
    plats = [{"x": 0, "y": 80, "w": 150}]
    coinL = []
    anim = 0
    nextX = 150
    clouds = []
    cfor let i = 0; i < 5; i += 1:
        clouds.push({"x": rnd(0, 300), "y": rnd(10, 40), "s": rnd(0.2, 0.5)})
    @arrow
    def _cbb8ct_25():
        while nextX < ((cam + W) + 80):
            const last = plats[plats.length - 1]
            const gap = rnd(14, 28 + ((speed - 46) * 0.5))
            const w = rnd(36, 96)
            const y = clamp(last.y + rnd(-20, 14), 46, 92)
            const x = (last.x + last.w) + gap
            plats.push({"x": x, "y": y, "w": w})
            cfor let i = 0; i < Math.floor(w / 18); i += 1:
                if Math.random() < 0.55:
                    coinL.push({"x": (x + 8) + (i * 16), "y": y - 12, "got": False})
            nextX = x + w
        plats = plats.filter(lambda p: (p.x + p.w) > (cam - 20))
        coinL = coinL.filter(lambda q: (q.x > (cam - 20)) and (not q.got))
    gen = _cbb8ct_25
    gen()
    @arrow
    def _cbb8ct_26(dt, h, p):
        anim += dt
        if S.over:
            return
        cam += speed * dt
        speed = Math.min(98, 46 + (cam * 0.012))
        gen()
        coyote = Math.max(0, coyote - dt)
        if (p.up or p.fire) and (ground or (coyote > 0)):
            vy = -122
            ground = False
            coyote = 0
        if (not (h.up or h.fire)) and (vy < (-38)):
            vy = -38
        prev = py
        vy += 330 * dt
        py += vy * dt
        ground = False
        if vy >= 0:
            for pl in plats:
                const sx = pl.x - cam
                if ((((px + 3) > sx) and ((px - 3) < (sx + pl.w))) and (prev <= (pl.y + 0.5))) and (py >= pl.y):
                    py = pl.y
                    vy = 0
                    ground = True
                    coyote = 0.08
                    break
        if ((not ground) and (coyote <= 0)) and (vy == 0):
            coyote = 0
        for q in coinL:
            if ((not q.got) and (Math.abs((q.x - cam) - px) < 6)) and (Math.abs(q.y - (py - 4)) < 8):
                q.got = True
                coins += 1
        if py > 120:
            S.over = True
        S.score = Math.floor(cam / 6) + (coins * 10)
    S.update = _cbb8ct_26
    @arrow
    def _cbb8ct_27(c):
        g = c.createLinearGradient(0, 0, 0, H)
        g.addColorStop(0, "#4cc9f0")
        g.addColorStop(1, "#bde7f7")
        c.fillStyle = g
        c.fillRect(0, 0, W, H)
        @arrow
        def _cbb8ct_28(q):
            const x = ((((q.x - (cam * q.s)) % 300) + 300) % 300) - 40
            rect(c, x, q.y, 22, 5, "#fff")
            rect(c, x + 4, q.y - 3, 12, 4, "#fff")
        clouds.forEach(_cbb8ct_28)
        cfor let i = 0; i < 6; i += 1:
            const x = (((((i * 70) - (cam * 0.25)) % 420) + 420) % 420) - 60
            c.fillStyle = "#7bc47f"
            c.beginPath()
            c.moveTo(x, 108)
            c.lineTo(x + 30, 66)
            c.lineTo(x + 60, 108)
            c.fill()
        @arrow
        def _cbb8ct_29(pl):
            sx = Math.round(pl.x - cam)
            rect(c, sx, pl.y, pl.w, 4, "#22c55e")
            rect(c, sx, pl.y + 4, pl.w, 40, "#92400e")
            cfor let q = 4; q < (pl.w - 4); q += 12:
                rect(c, sx + q, (pl.y + 10) + ((q % 3) * 6), 3, 2, "#78350f")
            rect(c, sx, pl.y, pl.w, 1, "#86efac")
        plats.forEach(_cbb8ct_29)
        @arrow
        def _cbb8ct_30(q):
            if not q.got:
                const sx = q.x - cam
                const w = (Math.abs(Math.sin((anim * 5) + q.x)) * 2) + 1
                rect(c, sx - (w / 2), q.y - 2, w, 5, "#fde047")
        coinL.forEach(_cbb8ct_30)
        run = Math.floor(anim * 10) % 2
        rect(c, px - 3, py - 8, 6, 8, "#2563eb")
        rect(c, px - 3, py - 8, 6, 2, "#ef4444")
        rect(c, px - 4, py - 9, 7, 1, "#ef4444")
        rect(c, px + 1, py - 6, 1, 1, "#0b1020")
        if ground:
            rect(c, (px - 3) + (run * 3), py - 1, 2, 1, "#1e3a8a")
        else:
            rect(c, px - 3, py - 2, 6, 1, "#1e3a8a")
        text(c, "SCORE " + S.score, 3, 2, "#0b1020", 7)
        text(c, "COINS " + coins, W - 3, 2, "#0b1020", 7, "right")
        if S.over:
            overlay(c, S)
    S.draw = _cbb8ct_27
    S.reward = lambda: Math.min(30, Math.floor(S.score / 30))
    return S
# ---------- Pixel Pong ----------
def pong():
    S = {"title": "PIXEL PONG", "help": "Up and Down (or W and S) move your paddle. First to 5 points wins!", "score": 0, "over": False}
    me = 54
    cpu = 54
    ball = {"x": 96, "y": 54, "vx": 70, "vy": 24}
    pm = 0
    pc = 0
    wait = 0.7
    won = False
    @arrow
    def _cbb8ct_31(dir):
        ball = {"x": 96, "y": rnd(30, 78), "vx": 70 * dir, "vy": rnd(-34, 34)}
        wait = 0.7
    serve = _cbb8ct_31
    @arrow
    def _cbb8ct_32(dt, h):
        if S.over:
            return
        me = clamp(me + ((((1 if h.down else 0) - (1 if h.up else 0)) * 100) * dt), 10, H - 10)
        cpu = clamp(cpu + ((clamp((ball.y + (Math.sin(performance.now() / 400) * 4)) - cpu, -1, 1) * (52 + (pm * 4))) * dt), 10, H - 10)
        if wait > 0:
            wait -= dt
            return
        ball.x += ball.vx * dt
        ball.y += ball.vy * dt
        if ball.y < 3:
            ball.y = 3
            ball.vy = Math.abs(ball.vy)
        if ball.y > (H - 3):
            ball.y = H - 3
            ball.vy = -Math.abs(ball.vy)
        if (((ball.vx < 0) and (ball.x < 8)) and (ball.x > 3)) and (Math.abs(ball.y - me) < 11):
            const o = (ball.y - me) / 11
            const v = Math.min(150, Math.abs(ball.vx) + 5)
            ball.vx = v
            ball.vy = o * 70
            ball.x = 8
        if (((ball.vx > 0) and (ball.x > (W - 8))) and (ball.x < (W - 3))) and (Math.abs(ball.y - cpu) < 11):
            const o = (ball.y - cpu) / 11
            const v = Math.min(150, Math.abs(ball.vx) + 5)
            ball.vx = -v
            ball.vy = o * 70
            ball.x = W - 8
        if ball.x < (-4):
            pc += 1
            serve(1)
        if ball.x > (W + 4):
            pm += 1
            serve(-1)
        S.score = Math.max(0, (pm * 10) - (pc * 4))
        if (pm >= 5) or (pc >= 5):
            won = pm >= 5
            S.over = True
    S.update = _cbb8ct_32
    @arrow
    def _cbb8ct_33(c):
        rect(c, 0, 0, W, H, "#050816")
        cfor let y = 2; y < H; y += 8:
            rect(c, 95, y, 2, 4, "#334155")
        text(c, String(pm), 70, 4, "#67e8f9", 14, "center")
        text(c, String(pc), 122, 4, "#f472b6", 14, "center")
        rect(c, 4, me - 10, 3, 20, "#67e8f9")
        rect(c, W - 7, cpu - 10, 3, 20, "#f472b6")
        rect(c, ball.x - 1, ball.y - 1, 3, 3, "#fde047")
        if S.over:
            overlay(c, S, "YOU WIN!" if won else "CPU WINS")
    S.draw = _cbb8ct_33
    S.reward = lambda: 15 if won else Math.min(8, pm * 2)
    return S
MAKERS = {"snake": snake, "invaders": invaders, "breakout": breakout, "runner": runner, "pong": pong}
window.PoolRetro = {"kinds": Object.keys(MAKERS), "make": lambda k: MAKERS[k](), "W": W, "H": H}
