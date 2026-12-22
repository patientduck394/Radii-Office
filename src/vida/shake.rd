# radix: js strict wrap
# Vida games, part 2: Poolshake Bar. Customers float up to the bar and show what they want (two or three ingredients). Add the right ingredients to the blender, blend, then give the
# Poolshake to the customer who ordered it before their patience runs out. Click the ingredients (or press 1 to 7), Blend (Space or Enter), and click the customer.
ING = [["Mango", "#fbbf24", "Ma"], ["Orange", "#f97316", "Or"], ["Coconut", "#f1f5f9", "Co"], ["Blue Lagoon", "#22d3ee", "Bl"], ["Mint", "#5eead4", "Mi"], ["Papaya", "#ff8a65", "Pa"], ["Ice", "#cffafe", "Ic"]]
SLOTS = [210, 480, 750]
SY = 218
SHELF_Y = 458
def shelfX(i):
    return 290 + i * 94
SKIN = ["#22d3ee", "#fb923c", "#67e8f9", "#fdba74", "#7dd3fc", "#fcd34d"]
def hexRgb(h):
    def map_i(i):
        return parseInt(h.slice(i, i + 2), 16)
    return [1, 3, 5].map(map_i)
def mixColor(ids):
    def map_i_2(i):
        return hexRgb(ING[i][1])
    cs = ids.map(map_i_2)
    n = cs.length
    def map_k(k):
        def reduce_a(a, c):
            return a + c[k]
        return Math.round(cs.reduce(reduce_a, 0) / n)
    return "rgb(" + [0, 1, 2].map(map_k).join(",") + ")"
def same(a, b):
    def all_x(x):
        return b.includes(x)
    return a.length == b.length and a.every(all_x)
def newOrder(S):
    n = 3 if S.level >= 2 and Math.random() < 0.5 + S.level * 0.1 else 2
    pool = [0, 1, 2, 3, 4, 5, 6]
    set = []
    while set.length < n:
        i = pool.splice(Math.floor(Math.random() * pool.length), 1)[0]
        set.push(i)
    def compare_a(a, b):
        return a - b
    return set.sort(compare_a)
def spawn(g, slot):
    S = g.S
    mx = Math.max(11, 27 - S.level * 2.4)
    S.custs[slot] = {"set": newOrder(S), "skin": SKIN[Math.floor(Math.random() * SKIN.length)], "pat": mx, "max": mx, "bob": Math.random() * 6, "mood": 0, "out": 0}
    g.tone(660, 0.12, "triangle", 0.05)
def addIng(g, i):
    S = g.S
    if S.blend.length >= 3 or S.blend.includes(i):
        g.tone(160, 0.1, "square", 0.04)
        return
    S.blend.push(i)
    g.tone(440 + i * 40, 0.1, "triangle", 0.06)
    g.burst(450, 330, 5, [ING[i][1], "#fff"], 120)
def blend(g):
    S = g.S
    if S.blend.length < 2:
        g.say("Add at least two ingredients!", 1.2)
        g.tone(160, 0.12, "square", 0.04)
        return
    def compare_a_2(a, b):
        return a - b
    S.cup = {"set": S.blend.slice().sort(compare_a_2), "color": mixColor(S.blend)}
    S.blend = []
    S.blendT = 0.7
    g.tone(300, 0.5, "sawtooth", 0.04)
    g.tone(520, 0.4, "triangle", 0.05)
    g.burst(150, 380, 14, ["#ffffff", "#22d3ee", "#f97316"], 200)
def serve(g, slot):
    S = g.S
    cu = S.custs[slot]
    if not cu or not S.cup:
        if cu and not S.cup:
            g.say("Blend a Poolshake first!", 1)
        return
    if same(S.cup.set, cu.set):
        gain = 10 + Math.round(cu.pat)
        g.score += gain
        S.served += 1
        S.level = 1 + Math.floor(S.served / 4)
        S.custs[slot] = None
        S.respawn[slot] = 1.2 + Math.random() * 1.5
        g.say("Yum! +" + gain, 1)
        g.tone(780, 0.18, "sine", 0.08)
        g.tone(1040, 0.22, "sine", 0.06)
        g.burst(SLOTS[slot], SY - 20, 24, ["#f97316", "#22d3ee", "#ffffff"], 340)
    else:
        cu.pat = Math.max(0, cu.pat - cu.max * 0.35)
        cu.mood = -1
        g.say("That is not my order!", 1.1)
        g.tone(180, 0.3, "sawtooth", 0.05)
        g.shake = 0.15
    S.cup = None
def cup(c, x, y, color, s):
    c.save()
    c.translate(x, y)
    c.scale(s, s)
    c.fillStyle = "rgba(8,80,110,.18)"
    c.beginPath()
    c.ellipse(0, 36, 24, 6, 0, 0, 7)
    c.fill()
    c.fillStyle = "rgba(255,255,255,.6)"
    c.beginPath()
    c.moveTo(-24, -30)
    c.lineTo(24, -30)
    c.lineTo(17, 34)
    c.lineTo(-17, 34)
    c.closePath()
    c.fill()
    c.save()
    c.clip()
    c.fillStyle = color
    c.fillRect(-26, -16, 52, 60)
    c.fillStyle = "rgba(255,255,255,.5)"
    c.fillRect(-26, -16, 52, 5)
    c.restore()
    c.strokeStyle = "#0891b2"
    c.lineWidth = 2.5
    c.beginPath()
    c.moveTo(-24, -30)
    c.lineTo(24, -30)
    c.lineTo(17, 34)
    c.lineTo(-17, 34)
    c.closePath()
    c.stroke()
    c.strokeStyle = "#f97316"
    c.lineWidth = 5
    c.beginPath()
    c.moveTo(6, -30)
    c.lineTo(16, -56)
    c.stroke()
    c.restore()
def glyph(c, i, x, y, r):
    c.fillStyle = ING[i][1]
    c.beginPath()
    c.arc(x, y, r, 0, 7)
    c.fill()
    c.strokeStyle = "rgba(8,80,110,.35)"
    c.lineWidth = 2
    c.stroke()
    c.fillStyle = "rgba(255,255,255,.55)"
    c.beginPath()
    c.ellipse(x - r * 0.3, y - r * 0.4, r * 0.4, r * 0.22, -0.5, 0, 7)
    c.fill()
    c.fillStyle = "#0c2f3f"
    c.font = "700 " + Math.round(r * 0.62) + "px \"Space Grotesk\", Inter, sans-serif"
    c.textAlign = "center"
    c.fillText(ING[i][2], x, y + r * 0.22)
def shake_2(onClose):
    def start_2(g):
        g.S = {"custs": [None, None, None], "respawn": [0.4, 1.8, 3.6], "blend": [], "cup": None, "blendT": 0, "hearts": 3, "served": 0, "level": 1}
    def key_2(g, k, down):
        if not down:
            return
        S = g.S
        n = +k
        if n >= 1 and n <= 7:
            addIng(g, n - 1)
        elif k == " " or k == "Enter":
            blend(g)
        elif k == "Backspace":
            S.blend = []
            S.cup = None
    def down_2(g, p):
        S = g.S
        for i in range(7):
            if Math.hypot(p.x - shelfX(i), p.y - SHELF_Y) < 38:
                addIng(g, i)
                return
        if p.x > 90 and p.x < 220 and p.y > 440 and p.y < 486:
            blend(g)
            return
        if p.x > 36 and p.x < 80 and p.y > 440 and p.y < 486:
            S.blend = []
            S.cup = None
            return
        for i in range(3):
            if S.custs[i] and Math.abs(p.x - SLOTS[i]) < 70 and p.y > 130 and p.y < 300:
                serve(g, i)
                return
    def update_2(g, dt):
        S = g.S
        S.blendT = Math.max(0, S.blendT - dt)
        slots = 3 if S.level >= 3 else (2 if S.level >= 2 else 2)
        for i in range(3):
            cu = S.custs[i]
            if cu:
                cu.pat -= dt
                cu.bob += dt * 2
                cu.mood = -1 if cu.pat < cu.max * 0.3 else (1 if cu.mood > 0 else (1 if cu.pat > cu.max * 0.6 else 0))
                if cu.pat <= 0:
                    S.hearts -= 1
                    S.custs[i] = None
                    S.respawn[i] = 1.5 + Math.random() * 1.5
                    g.say("A customer left!", 1.1)
                    g.tone(150, 0.4, "sawtooth", 0.06)
                    g.shake = 0.2
                    if S.hearts <= 0:
                        g.over("Closing time! Coins: " + g.score)
                        return
            elif i < slots + (1 if S.level >= 3 else 0):
                S.respawn[i] -= dt
                if S.respawn[i] <= 0:
                    spawn(g, i)
    def draw_2(g):
        c = g.c
        S = g.S
        W = g.W
        H = g.H
        t = g.t
        if not S.custs:
            js(r"""S.custs = [null, null, null], S.blend = [], S.hearts = 3, S.level = 1, S.blendT = 0, S.respawn = [0, 0, 0];""")
        c.fillStyle = "#ffffff"
        c.fillRect(0, 0, W, H)
        c.fillStyle = "rgba(6,182,212,.14)"
        for x in range(20, W, 34):
            for y in range(90, 300, 34):
                c.beginPath()
                c.arc(x, y, 1.8 + (Math.sin(t * 1.4 + x * 0.02 + y * 0.03) + 1) * 0.6, 0, 7)
                c.fill()
        wg = c.createLinearGradient(0, 110, 0, 310)
        wg.addColorStop(0, "#7ee7f6")
        wg.addColorStop(1, "#17b8d8")
        c.fillStyle = wg
        c.fillRect(0, 150, W, 160)
        c.strokeStyle = "rgba(255,255,255,.55)"
        c.lineWidth = 3
        c.beginPath()
        cfor let x = 0; x <= W; x += 12:
            const y = 150 + Math.sin(t * 2 + x * 0.03) * 4
            c.lineTo(x, y) if x else c.moveTo(x, y)
        c.stroke()
        for i in range(14):
            c.fillStyle = "#ffffff" if i % 2 else "#f97316"
            c.fillRect(i * 70, 0, 70, 56)
            c.beginPath()
            c.arc(i * 70 + 35, 56, 35, 0, Math.PI)
            c.fill()
        c.fillStyle = "rgba(8,80,110,.15)"
        c.fillRect(0, 96, W, 5)
        # customers
        for i in range(3):
            cu = S.custs[i]
            if not cu:
                continue
            const x = SLOTS[i]
            const y = SY + Math.sin(cu.bob) * 4
            hover = g.mouse and Math.abs(g.mouse.x - x) < 70 and g.mouse.y > 130 and g.mouse.y < 300 and S.cup
            c.fillStyle = "rgba(8,80,110,.25)"
            c.beginPath()
            c.ellipse(x + 4, y + 44, 56, 16, 0, 0, 7)
            c.fill()
            for k in range(8):
                c.fillStyle = "#fff" if k % 2 else "#f97316"
                c.beginPath()
                c.moveTo(x, y + 36)
                c.ellipse(x, y + 36, 52, 15, 0, k * Math.PI / 4, (k + 1) * Math.PI / 4)
                c.closePath()
                c.fill()
            c.fillStyle = cu.skin
            c.beginPath()
            c.arc(x, y, 38, 0, 7)
            c.fill()
            c.fillStyle = "rgba(255,255,255,.5)"
            c.beginPath()
            c.ellipse(x - 12, y - 16, 14, 8, -0.5, 0, 7)
            c.fill()
            c.fillStyle = "#0c2f3f"
            c.beginPath()
            c.arc(x - 13, y - 4, 4, 0, 7)
            c.arc(x + 13, y - 4, 4, 0, 7)
            c.fill()
            c.strokeStyle = "#0c2f3f"
            c.lineWidth = 3
            c.beginPath()
            if cu.mood < 0:
                c.arc(x, y + 22, 9, 1.15 * Math.PI, 1.85 * Math.PI)
            elif cu.mood > 0:
                c.arc(x, y + 8, 11, 0.15 * Math.PI, 0.85 * Math.PI)
            else:
                c.moveTo(x - 8, y + 16)
                c.lineTo(x + 8, y + 16)
            c.stroke()
            if hover:
                c.strokeStyle = "#f97316"
                c.lineWidth = 4
                c.setLineDash([8, 6])
                c.beginPath()
                c.arc(x, y, 50, 0, 7)
                c.stroke()
                c.setLineDash([])
            # the order
            const n = cu.set.length
            bw = 30 + n * 40
            const by = 104
            c.fillStyle = "#ffffff"
            g.rr(x - bw / 2, by, bw, 62, 16)
            c.fill()
            c.strokeStyle = "#22d3ee"
            c.lineWidth = 2.5
            g.rr(x - bw / 2, by, bw, 62, 16)
            c.stroke()
            c.fillStyle = "#ffffff"
            c.beginPath()
            c.moveTo(x - 9, by + 61)
            c.lineTo(x + 9, by + 61)
            c.lineTo(x, by + 76)
            c.closePath()
            c.fill()
            c.stroke()
            c.fillStyle = "#fff"
            c.fillRect(x - 8, by + 58, 16, 5)
            def each_id(id, k):
                return glyph(c, id, x - (n - 1) * 20 + k * 40, by + 31, 15)
            cu.set.forEach(each_id)
            pw = 110
            pr = Math.max(0, cu.pat / cu.max)
            c.fillStyle = "rgba(15,23,42,.18)"
            g.rr(x - pw / 2, y + 62, pw, 9, 5)
            c.fill()
            c.fillStyle = "#22d3ee" if pr > 0.5 else ("#fbbf24" if pr > 0.25 else "#f97316")
            g.rr(x - pw / 2, y + 62, Math.max(8, pw * pr), 9, 5)
            c.fill()
        # the counter
        cg = c.createLinearGradient(0, 310, 0, H)
        cg.addColorStop(0, "#e6fbfe")
        cg.addColorStop(1, "#bff0f7")
        c.fillStyle = cg
        c.fillRect(0, 310, W, H - 310)
        c.fillStyle = "#f97316"
        c.fillRect(0, 306, W, 9)
        c.fillStyle = "#ffffff"
        for x in range(0, W, 34):
            c.fillRect(x, 306, 17, 9)
        # blender
        bx = 150
        by2 = 372
        c.fillStyle = "rgba(8,80,110,.2)"
        c.beginPath()
        c.ellipse(bx, by2 + 78, 54, 10, 0, 0, 7)
        c.fill()
        c.fillStyle = "#0891b2"
        g.rr(bx - 42, by2 + 50, 84, 28, 10)
        c.fill()
        c.fillStyle = "rgba(255,255,255,.65)"
        c.beginPath()
        c.moveTo(bx - 40, by2 - 40)
        c.lineTo(bx + 40, by2 - 40)
        c.lineTo(bx + 30, by2 + 50)
        c.lineTo(bx - 30, by2 + 50)
        c.closePath()
        c.fill()
        c.save()
        c.beginPath()
        c.moveTo(bx - 40, by2 - 40)
        c.lineTo(bx + 40, by2 - 40)
        c.lineTo(bx + 30, by2 + 50)
        c.lineTo(bx - 30, by2 + 50)
        c.closePath()
        c.clip()
        def each_id_2(id, k):
            c.fillStyle = ING[id][1]
            c.fillRect(bx - 44, by2 + 50 - (k + 1) * 30 + (Math.sin(t * 40 + k) * 3 if S.blendT > 0 else 0), 88, 30)
        S.blend.forEach(each_id_2)
        c.restore()
        c.strokeStyle = "#0891b2"
        c.lineWidth = 3
        c.beginPath()
        c.moveTo(bx - 40, by2 - 40)
        c.lineTo(bx + 40, by2 - 40)
        c.lineTo(bx + 30, by2 + 50)
        c.lineTo(bx - 30, by2 + 50)
        c.closePath()
        c.stroke()
        c.fillStyle = "#f97316"
        g.rr(bx - 46, by2 - 52, 92, 14, 7)
        c.fill()
        # ready cup
        if S.cup:
            cup(c, 250, 392, S.cup.color, 1)
            c.textAlign = "center"
            c.fillStyle = "#ea580c"
            c.font = g.font(700, 13)
            c.fillText("Ready! Click a customer", 250, 452)
        # buttons
        bg = c.createLinearGradient(90, 0, 220, 0)
        bg.addColorStop(0, "#f97316")
        bg.addColorStop(1, "#ea580c")
        c.fillStyle = bg
        g.rr(90, 440, 130, 46, 16)
        c.fill()
        c.fillStyle = "#fff"
        c.textAlign = "center"
        c.font = g.font(700, 18)
        c.fillText("Blend", 155, 470)
        c.fillStyle = "#ffffff"
        g.rr(36, 440, 44, 46, 14)
        c.fill()
        c.strokeStyle = "#cbd5e1"
        c.lineWidth = 2
        g.rr(36, 440, 44, 46, 14)
        c.stroke()
        c.strokeStyle = "#64748b"
        c.lineWidth = 3
        c.beginPath()
        c.moveTo(48, 454)
        c.lineTo(68, 454)
        c.moveTo(52, 454)
        c.lineTo(53, 474)
        c.lineTo(63, 474)
        c.lineTo(64, 454)
        c.stroke()
        for i in range(7):
            const x = shelfX(i)
            const on = S.blend.includes(i)
            hov = g.mouse and Math.hypot(g.mouse.x - x, g.mouse.y - SHELF_Y) < 38
            c.fillStyle = "#ffedd5" if on else "#ffffff"
            c.beginPath()
            c.arc(x, SHELF_Y, 36, 0, 7)
            c.fill()
            c.strokeStyle = "#f97316" if on else ("#22d3ee" if hov else "#cbd5e1")
            c.lineWidth = 4 if on else 3
            c.stroke()
            glyph(c, i, x, SHELF_Y, 22)
            c.fillStyle = "#334155"
            c.font = g.font(600, 12)
            c.textAlign = "center"
            c.fillText(ING[i][0], x, SHELF_Y + 52)
            c.fillStyle = "#94a3b8"
            c.font = g.font(700, 11)
            c.fillText(String(i + 1), x - 28, SHELF_Y - 24)
        # cup in hand
        if S.cup and g.mouse:
            cup(c, g.mouse.x + 24, g.mouse.y + 24, S.cup.color, 0.6)
        # HUD
        c.textAlign = "left"
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 14)
        c.fillText("COINS", 24, 92)
        c.font = g.font(700, 30)
        c.fillText(String(g.score or 0), 24, 124)
        c.textAlign = "right"
        c.fillStyle = "#0891b2"
        c.font = g.font(700, 14)
        c.fillText("LEVEL " + S.level, W - 24, 92)
        for i in range(3):
            const x = W - 36 - i * 30
            const on = i < S.hearts
            c.fillStyle = "#f97316" if on else "rgba(148,163,184,.4)"
            c.beginPath()
            c.arc(x, 112, 10, 0, 7)
            c.fill()
            c.fillStyle = "#fff" if on else "rgba(255,255,255,.6)"
            c.beginPath()
            c.arc(x, 112, 4, 0, 7)
            c.fill()
    return window.GameKit.run({"title": ["Poolshake", "Bar"], "sub": "Blend the right Poolshake and serve it to the customer who ordered it!", "bestKey": "vida_shake_best", "unit": " coins", "onClose": onClose, "help": ["Click the ingredients (or press 1 to 7), then Blend (Space or Enter)", "Click the customer to serve  ·  Backspace empties the blender  ·  Be quick, patience runs out!"], "start": start_2, "key": key_2, "down": down_2, "update": update_2, "draw": draw_2})
window.GameKit.shake = shake_2
