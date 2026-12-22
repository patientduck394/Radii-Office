# radix: js strict wrap
# Vida games, part 4: Lap Splash, a swimming race seen from above. Four lanes, three rivals. Swim by tapping Left and Right (or A and D, or click) in rhythm: each stroke pushes you forward and the water slows you down
# again. Change lanes with Up and Down (or the mouse) to dodge floaties and pick up the orange speed rings. First to the wall wins.
TRACK = 5200
LANES = 4
def LY(i):
    return 150 + i * 100
TOPY = 100
BOTY = 500
def rr(n, a, b):
    return Math.max(a, Math.min(b, n))
def rnd(a, b):
    return a + Math.random() * (b - a)
CAPS = ["#22d3ee", "#f97316", "#ffffff", "#5eead4"]
def build():
    obs = []
    toks = []
    x = 780
    while x < TRACK - 420:
        free = Math.floor(Math.random() * LANES)
        n = 1 if Math.random() < 0.55 else 2
        used = []
        for k in range(n):
            let ln
            do:
                ln = Math.floor(Math.random() * LANES)
            while ln == free or used.includes(ln)
            used.push(ln)
            obs.push({"x": x + rnd(-20, 20), "lane": ln, "type": "ring" if Math.random() < 0.6 else "ball", "hit": 0})
        if Math.random() < 0.7:
            toks.push({"x": x + rnd(90, 150), "lane": free, "taken": False})
        x += rnd(190, 280)
    return {"obs": obs, "toks": toks}
def swim_2(onClose):
    def start_2(g):
        w = build()
        def map_ln(ln, i):
            return {"me": False, "x": 0, "y": LY(ln), "lane": ln, "v": 0, "cap": CAPS[i + 1], "ph": Math.random() * 6, "fin": 0, "base": 285 + i * 14 + rnd(-10, 10), "burst": Math.random() * 6}
        g.S = {"obs": w.obs, "toks": w.toks, "t": 0, "cd": 3.4, "tokens": 0, "done": False, "finishT": 0, "order": [], "useMouse": False, "side": 0, "lastTap": -9, "sw": [{"me": True, "x": 0, "y": LY(1), "lane": 1, "v": 0, "cap": CAPS[0], "ph": 0, "fin": 0}, *[0, 2, 3].map(map_ln)]}
    def key_2(g, k, down):
        S = g.S
        if not down or S.cd > 0:
            return
        me = S.sw[0]
        if k == "ArrowUp" or k == "w":
            me.lane = rr(me.lane - 1, 0, 3)
            S.useMouse = False
        elif k == "ArrowDown" or k == "s":
            me.lane = rr(me.lane + 1, 0, 3)
            S.useMouse = False
        elif k == "ArrowLeft" or k == "a":
            stroke(g, -1)
        elif k == "ArrowRight" or k == "d":
            stroke(g, 1)
    def down_2(g):
        S = g.S
        if S.cd > 0:
            return
        stroke(g, -S.side or 1)
    def move_2(g, p):
        S = g.S
        if not S:
            return
        S.useMouse = True
        S.mouseLane = rr(Math.floor((p.y - TOPY) / 100), 0, 3)
    def update_2(g, dt):
        S = g.S
        me = S.sw[0]
        if S.cd > 0:
            before = Math.ceil(S.cd)
            S.cd -= dt
            if Math.ceil(S.cd) != before and S.cd > 0:
                g.tone(520, 0.12, "triangle", 0.06)
            if S.cd <= 0:
                g.say("GO!", 0.8)
                g.tone(880, 0.3, "sine", 0.08)
        elif not S.done:
            S.t += dt
        if S.useMouse and S.mouseLane != None:
            me.lane = S.mouseLane
        def each_s(s, i):
            if s.fin:
                s.v *= Math.pow(0.4, dt)
                s.x += s.v * dt
                return
            if not s.me and S.cd <= 0:
                s.burst -= dt
                tgt = s.base + Math.sin(S.t * 0.9 + i * 2) * 36 + (50 if s.burst < 0 else 0)
                if s.burst < -0.7:
                    s.burst = rnd(2, 5)
                s.v += (tgt - s.v) * Math.min(1, dt * 2.4)
                def find_o(o):
                    return o.lane == s.lane and o.x - s.x > 30 and o.x - s.x < 200
                near = S.obs.find(find_o)
                if near and Math.random() < dt * 3:
                    def keep_l(l):
                        def any_o(o):
                            return o.lane == l and Math.abs(o.x - near.x) < 120
                        return l >= 0 and l < LANES and not S.obs.some(any_o)
                    opts = [s.lane - 1, s.lane + 1].filter(keep_l)
                    if opts.length:
                        s.lane = opts[Math.floor(Math.random() * opts.length)]
            s.y += (LY(s.lane) - s.y) * Math.min(1, dt * 9)
            if s.me:
                s.v *= Math.exp(-1.75 * dt)
            s.v = rr(s.v, 0, 470)
            s.x += s.v * dt
            s.ph += s.v * dt * 0.045
            def each_o(o):
                if o.lane == s.lane and Math.abs(o.x - s.x) < 40 and Math.abs(s.y - LY(o.lane)) < 40 and not (o.hitBy and o.hitBy.includes(s)):
                    (o.hitBy := o.hitBy or []).push(s)
                    s.v *= 0.3
                    o.hit = 0.4
                    if s.me:
                        g.shake = 0.2
                        g.tone(170, 0.25, "sawtooth", 0.05)
                        g.say("Splash! Slowed down", 0.8)
            S.obs.forEach(each_o)
            if s.me:
                def each_tk(tk):
                    if not tk.taken and tk.lane == s.lane and Math.abs(tk.x - s.x) < 34:
                        tk.taken = True
                        s.v = Math.min(470, s.v + 120)
                        S.tokens += 1
                        g.tone(900, 0.12, "sine", 0.07)
                        g.burst(640, s.y, 12, ["#f97316", "#fff"], 220)
                S.toks.forEach(each_tk)
            if s.x >= TRACK and not s.fin:
                s.fin = S.t
                S.order.push(s)
                if s.me:
                    place = S.order.length
                    pts = Math.max(0, Math.round(1200 - S.t * 45 + S.tokens * 20 + (4 - place) * 120))
                    g.score = pts
                    S.done = True
                    def later():
                        if g.mode == "play":
                            g.over(["1st", "2nd", "3rd", "4th"][place - 1] + " place in " + S.t.toFixed(1) + "s  ·  " + pts + " points")
                    setTimeout(later, 900)
        S.sw.forEach(each_s)
        def each_o_2(o):
            o.hit = Math.max(0, o.hit - dt)
        S.obs.forEach(each_o_2)
    def draw_2(g):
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
        cx = rr(me.x - 250, 0, TRACK - W + 160)
        c.fillStyle = "#ffffff"
        c.fillRect(0, 0, W, H)
        c.fillStyle = "rgba(6,182,212,.12)"
        for x in range(20, W, 34):
            for y in range(14, 84, 34):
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
        for k in range(6):
            c.beginPath()
            cfor let i = 0; i <= W; i += 14:
                yy = TOPY + 30 + k * 70 + Math.sin(tm * 1.4 + (i + cx) * 0.03 + k * 1.7) * 6
                c.lineTo(i, yy) if i else c.moveTo(i, yy)
            c.stroke()
        c.strokeStyle = "rgba(8,80,110,.25)"
        c.lineWidth = 6
        for i in range(LANES):
            const y = LY(i)
            for x in range(-(cx % 160), W, 160):
                c.beginPath()
                c.moveTo(x, y)
                c.lineTo(x + 70, y)
                c.stroke()
        # lane ropes
        cfor let i = 0; i <= LANES; i += 1:
            const y = TOPY + i * 100
            for x in range(-(cx % 14), W, 14):
                c.fillStyle = "#f97316" if Math.floor((x + cx) / 14) % 3 == 0 else "#ffffff"
                c.beginPath()
                c.arc(x, y, 5 if i == 0 or i == LANES else 4, 0, 7)
                c.fill()
        # start wall and the finish
        if cx < 80:
            c.fillStyle = "#ffffff"
            c.fillRect(0, TOPY, 70 - cx, BOTY - TOPY)
        fx = TRACK - cx
        if fx < W + 60:
            for k in range(20):
                c.fillStyle = "#0c2f3f" if k % 2 else "#ffffff"
                c.fillRect(fx, TOPY + k * 20, 14, 20)
                c.fillStyle = "#ffffff" if k % 2 else "#0c2f3f"
                c.fillRect(fx + 14, TOPY + k * 20, 14, 20)
            c.fillStyle = "#fff"
            c.fillRect(fx + 28, TOPY, W, BOTY - TOPY)
        # obstacles and rings
        def each_tk_2(tk):
            if tk.taken:
                return
            const x = tk.x - cx
            const y = LY(tk.lane)
            if x < -40 or x > W + 40:
                return
            c.strokeStyle = "#f97316"
            c.lineWidth = 7
            c.beginPath()
            c.arc(x, y, 15 + Math.sin(tm * 6 + tk.x) * 1.5, 0, 7)
            c.stroke()
            c.strokeStyle = "#fff"
            c.lineWidth = 2.5
            c.beginPath()
            c.arc(x, y, 15, 0.3, 1.8)
            c.stroke()
        S.toks.forEach(each_tk_2)
        def each_o_3(o):
            const x = o.x - cx
            const y = LY(o.lane) + Math.sin(tm * 2 + o.x) * 3
            if x < -60 or x > W + 60:
                return
            c.fillStyle = "rgba(8,80,110,.25)"
            c.beginPath()
            c.ellipse(x + 4, y + 6, 30, 26, 0, 0, 7)
            c.fill()
            if o.type == "ring":
                for k in range(8):
                    c.fillStyle = "#fff" if k % 2 else "#f97316"
                    c.beginPath()
                    c.moveTo(x, y)
                    c.arc(x, y, 28 + o.hit * 8, k * Math.PI / 4, (k + 1) * Math.PI / 4)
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
                c.arc(0, 0, 24 + o.hit * 8, 0, 7)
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
        S.obs.forEach(each_o_3)
        # swimmers
        def compare_a(a, b):
            return a.y - b.y
        def each_s_2(s):
            const x = s.x - cx
            const y = s.y
            if x < -80 or x > W + 80:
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
            c.lineTo(14 + 22 * Math.cos(sw), -8 - 16 * Math.sin(sw) - 8)
            c.moveTo(14, 8)
            c.lineTo(14 + 22 * Math.cos(-sw), 8 + 16 * Math.sin(-sw) + 8)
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
            for k in range(3):
                c.beginPath()
                c.arc(-40 - k * 11 - s.ph * 7 % 9, Math.sin(s.ph + k) * 4, 3 - k * 0.6, 0, 7)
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
        S.sw.slice().sort(compare_a).forEach(each_s_2)
        c.restore()
        c.fillStyle = "#fff"
        c.fillRect(0, BOTY + 4, W, H - BOTY)
        # HUD: a little map of the race, the speed and the clock
        c.fillStyle = "rgba(15,23,42,.12)"
        g.rr(40, 36, W - 80, 10, 5)
        c.fill()
        def each_s_3(s):
            c.fillStyle = s.cap
            c.strokeStyle = "#0891b2"
            c.lineWidth = 2
            c.beginPath()
            c.arc(40 + (W - 80) * Math.min(1, s.x / TRACK), 41, 9 if s.me else 7, 0, 7)
            c.fill()
            c.stroke()
        S.sw.forEach(each_s_3)
        c.textAlign = "left"
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 14)
        c.fillText("TIME", 40, 78)
        c.font = g.font(700, 26)
        c.fillText((S.t or 0).toFixed(1) + "s", 92, 80)
        c.textAlign = "center"
        c.fillStyle = "#0891b2"
        c.font = g.font(700, 13)
        c.fillText("SPEED", W / 2 - 80, 78)
        c.fillStyle = "rgba(15,23,42,.12)"
        g.rr(W / 2 - 40, 66, 160, 12, 6)
        c.fill()
        sp = rr(me.v / 470, 0, 1)
        c.fillStyle = "#f97316" if sp > 0.7 else "#22d3ee"
        g.rr(W / 2 - 40, 66, Math.max(10, 160 * sp), 12, 6)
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
            n = String(Math.ceil(S.cd))
            c.strokeText("Ready" if S.cd > 3 else n, W / 2, 330)
            c.fillText("Ready" if S.cd > 3 else n, W / 2, 330)
    return window.GameKit.run({"title": ["Lap", "Splash"], "sub": "Swim to the wall before your rivals!", "bestKey": "vida_swim_best", "unit": " points", "onClose": onClose, "help": ["Tap Left and Right (or A and D, or click) in rhythm to swim", "Up and Down (or the mouse) change lanes  ·  dodge floaties, grab the orange rings"], "start": start_2, "key": key_2, "down": down_2, "move": move_2, "update": update_2, "draw": draw_2})
window.GameKit.swim = swim_2
def stroke(g, side):
    S = g.S
    me = S.sw[0]
    if S.cd > 0 or me.fin:
        return
    now = S.t
    gap = now - S.lastTap
    alt = side != S.side
    imp = 118 if alt else 34
    if alt and gap > 0.14 and gap < 0.36:
        imp *= 1.22
    me.v += imp
    me.ph += 0.9
    S.side = side
    S.lastTap = now
    g.tone(300 + (60 if alt else 0), 0.06, "triangle", 0.03)
