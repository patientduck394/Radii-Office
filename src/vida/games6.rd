# radix: js wrap
# Vida games, part 11: Poolfight. Start in the Poolside Plaza: walk around, test your gear on the training floaty, and visit Coach Wave's shop to buy and upgrade your pool noodle and your water guns.
# Then walk through the gate to the arena and fight wave after wave of water-fight rivals. Your coins and gear are saved on this computer.
js("'use strict'")
W = 960
H = 540
rnd = lambda a, b: a + (Math.random() * (b - a))
clamp = lambda v, a, b: Math.max(a, Math.min(b, v))
TAU = Math.PI * 2
KEY = "vida_fight_save"
GUNS = {"pistol": {"name": "Splash Pistol", "desc": "Quick and cheap. It never leaves you dry.", "price": 0, "dmg": 6, "cd": 0.22, "tank": 24, "regen": 5, "use": 1, "spd": 620, "range": 520, "n": 1, "spread": 0.03, "col": "#22d3ee"}, "rifle": {"name": "Soaker Rifle", "desc": "Long range and hits hard, but thirsty.", "price": 150, "dmg": 15, "cd": 0.5, "tank": 20, "regen": 3, "use": 3, "spd": 920, "range": 800, "n": 1, "spread": 0.01, "col": "#0891b2"}, "shotgun": {"name": "Shower Shotgun", "desc": "A burst of drops. Great up close.", "price": 260, "dmg": 5, "cd": 0.8, "tank": 30, "regen": 4, "use": 8, "spd": 700, "range": 330, "n": 6, "spread": 0.36, "col": "#f97316"}, "hose": {"name": "Hose Blaster", "desc": "A nonstop stream of water.", "price": 380, "dmg": 2.8, "cd": 0.05, "tank": 80, "regen": 9, "use": 0.8, "spd": 700, "range": 430, "n": 1, "spread": 0.12, "col": "#38bdf8"}, "bubble": {"name": "Bubble Wand", "desc": "Big slow bubbles float through rivals.", "price": 300, "dmg": 9, "cd": 0.45, "tank": 26, "regen": 4, "use": 3, "mode": "bubble", "spd": 170, "range": 560, "col": "#a5f3fc"}, "whirl": {"name": "Whirlpool Gun", "desc": "Spawns a whirlpool that drags rivals in.", "price": 340, "dmg": 5, "cd": 0.9, "tank": 30, "regen": 3, "use": 6, "mode": "whirl", "spd": 480, "range": 520, "col": "#818cf8"}, "boom": {"name": "Squirt Boomerang", "desc": "Flies out, curves back and hits twice.", "price": 420, "dmg": 12, "cd": 0.8, "tank": 26, "regen": 3.5, "use": 4, "mode": "boom", "range": 340, "col": "#fde047"}, "jelly": {"name": "Jelly Launcher", "desc": "Jellyfish that swim after the nearest rival.", "price": 440, "dmg": 14, "cd": 0.7, "tank": 24, "regen": 3, "use": 5, "mode": "jelly", "spd": 300, "range": 700, "col": "#f472b6"}, "mine": {"name": "Water Mines", "desc": "Leave mines that burst when rivals walk by.", "price": 520, "dmg": 40, "cd": 0.6, "tank": 32, "regen": 3, "use": 8, "mode": "mine", "splash": 80, "range": 260, "col": "#0e7490"}, "turret": {"name": "Sprinkler Turret", "desc": "Plants a spinning sprinkler for 9 seconds.", "price": 640, "dmg": 3.6, "cd": 1.2, "tank": 34, "regen": 2.5, "use": 14, "mode": "turret", "range": 300, "col": "#34d399"}, "tidal": {"name": "Tidal Wave", "desc": "A big wave that shoves rivals and swats shots.", "price": 760, "dmg": 18, "cd": 1.0, "tank": 36, "regen": 2.5, "use": 12, "mode": "tidal", "spd": 360, "range": 420, "col": "#38bdf8"}, "balloon": {"name": "Water Balloon", "desc": "Throw a balloon: it bursts and leaves a soggy puddle that slows rivals.", "price": 280, "dmg": 20, "cd": 0.8, "tank": 28, "regen": 3, "use": 7, "mode": "balloon", "splash": 70, "range": 520, "col": "#60a5fa"}, "launcher": {"name": "Balloon Launcher", "desc": "Lobs a balloon that bursts in a big splash.", "price": 520, "dmg": 32, "cd": 1.1, "tank": 30, "regen": 2.5, "use": 10, "lob": True, "splash": 85, "spd": 0, "range": 600, "n": 1, "spread": 0, "col": "#fb923c"}}
ORDER = ["pistol", "rifle", "shotgun", "bubble", "whirl", "hose", "boom", "jelly", "launcher", "mine", "turret", "tidal", "balloon"]
NOODLE_COST = [60, 120, 200, 320, 500]
NCOL = ["#22d3ee", "#34d399", "#fcd34d", "#f97316", "#f43f5e", None]
# melee weapons: swing them with Space or right click, switch with V. The Pool Noodle is the starter; the others are bought at Coach Wave's shop and upgraded like guns.
MELEE = {"noodle": {"name": "Pool Noodle", "desc": "A wide, friendly slap. Swats water out of the air.", "price": 0, "dmg": 14, "reach": 64, "cd": 0.5, "arc": 2.0, "col": "#22d3ee"}, "paddle": {"name": "Kickboard Paddle", "desc": "A wide, heavy swat that shoves rivals far away.", "price": 220, "dmg": 22, "reach": 58, "cd": 0.7, "arc": 2.6, "knock": 1.7, "col": "#38bdf8"}, "flipper": {"name": "Flipper Slap", "desc": "Lightning-quick slaps, best up close.", "price": 260, "dmg": 9, "reach": 50, "cd": 0.22, "arc": 2.2, "col": "#f97316"}, "trident": {"name": "Pool Trident", "desc": "A long, narrow jab with the best reach.", "price": 300, "dmg": 26, "reach": 108, "cd": 0.65, "arc": 0.9, "knock": 1.2, "col": "#34d399"}, "sponge": {"name": "Mega Sponge", "desc": "Soaks rivals so they walk slower for a moment.", "price": 340, "dmg": 16, "reach": 60, "cd": 0.55, "arc": 2.0, "soak": True, "col": "#facc15"}, "oar": {"name": "Giant Oar", "desc": "A slow, huge sweep that clears a crowd.", "price": 420, "dmg": 34, "reach": 94, "cd": 1.0, "arc": 3.4, "knock": 1.3, "col": "#a16207"}, "ring": {"name": "Life Ring Spin", "desc": "Spin a ring all the way around you.", "price": 480, "dmg": 18, "reach": 66, "cd": 0.9, "arc": 6.4, "knock": 1.1, "col": "#f43f5e"}}
MELEE_ORDER = ["noodle", "paddle", "flipper", "trident", "sponge", "oar", "ring"]
meleeLv = lambda sv, k: sv.noodle if (k == "noodle") else ((sv.melees and sv.melees[k]) or 0)
meleeUp = lambda sv, k: NOODLE_COST[sv.noodle - 1] if (k == "noodle") else Math.round((MELEE[k].price * 0.5) * meleeLv(sv, k))
meleeMax = lambda k: 6 if (k == "noodle") else 5
# one shape for every melee weapon, drawn along the +x direction from 10 to reach (used in the swing, in the hand and in the shop)
def meleeSprite(c, k, reach, lv):
    c.save()
    c.lineCap = "round"
    c.lineJoin = "round"
    M = MELEE[k] or MELEE.noodle
    if k == "paddle":
        c.strokeStyle = "#0c4a6e"
        c.lineWidth = 6
        c.beginPath()
        c.moveTo(10, 0)
        c.lineTo(reach * 0.55, 0)
        c.stroke()
        c.fillStyle = M.col
        c.beginPath()
        c.ellipse(reach * 0.78, 0, reach * 0.24, reach * 0.2, 0, 0, 7)
        c.fill()
        c.strokeStyle = "#fff"
        c.lineWidth = 2
        c.stroke()
    elif k == "flipper":
        c.fillStyle = M.col
        c.beginPath()
        c.moveTo(10, -4)
        c.quadraticCurveTo(reach * 0.5, (-reach) * 0.42, reach, (-reach) * 0.28)
        c.lineTo(reach, reach * 0.28)
        c.quadraticCurveTo(reach * 0.5, reach * 0.42, 10, 4)
        c.closePath()
        c.fill()
        c.strokeStyle = "#c2410c"
        c.lineWidth = 2
        c.stroke()
    elif k == "trident":
        c.strokeStyle = "#475569"
        c.lineWidth = 5
        c.beginPath()
        c.moveTo(10, 0)
        c.lineTo(reach - 18, 0)
        c.stroke()
        c.strokeStyle = M.col
        c.lineWidth = 4
        c.beginPath()
        c.moveTo(reach - 22, -9)
        c.lineTo(reach - 22, 9)
        c.moveTo(reach - 22, 0)
        c.lineTo(reach, 0)
        c.moveTo(reach - 22, -9)
        c.lineTo(reach - 4, -9)
        c.moveTo(reach - 22, 9)
        c.lineTo(reach - 4, 9)
        c.stroke()
    elif k == "sponge":
        c.fillStyle = M.col
        c.beginPath()
        c.roundRect(10, -13, reach - 10, 26, 8) if c.roundRect else c.rect(10, -13, reach - 10, 26)
        c.fill()
        c.strokeStyle = "#a16207"
        c.lineWidth = 2
        c.stroke()
        c.fillStyle = "#ca8a04"
        cfor let i = 0; i < 5; i += 1:
            c.beginPath()
            c.arc(20 + (i * ((reach - 30) / 4)), 5 if (i % 2) else (-5), 3, 0, 7)
            c.fill()
    elif k == "oar":
        c.strokeStyle = "#78350f"
        c.lineWidth = 6
        c.beginPath()
        c.moveTo(10, 0)
        c.lineTo(reach - 22, 0)
        c.stroke()
        c.fillStyle = M.col
        c.beginPath()
        c.ellipse(reach - 12, 0, 20, 11, 0, 0, 7)
        c.fill()
        c.strokeStyle = "#fef3c7"
        c.lineWidth = 2
        c.stroke()
    elif k == "ring":
        c.strokeStyle = "#fff"
        c.lineWidth = 12
        c.beginPath()
        c.arc(reach * 0.55, 0, reach * 0.36, 0, 7)
        c.stroke()
        c.strokeStyle = M.col
        c.lineWidth = 12
        c.setLineDash([14, 14])
        c.beginPath()
        c.arc(reach * 0.55, 0, reach * 0.36, 0, 7)
        c.stroke()
        c.setLineDash([])
    else:
        c.strokeStyle = noodleFill(c, lv, 0, 0, reach, 0)
        c.lineWidth = 11
        c.beginPath()
        c.moveTo(10, 0)
        c.lineTo(reach, 0)
        c.stroke()
        c.strokeStyle = "rgba(255,255,255,.7)"
        c.lineWidth = 3
        c.setLineDash([9, 12])
        c.beginPath()
        c.moveTo(10, 0)
        c.lineTo(reach, 0)
        c.stroke()
        c.setLineDash([])
    c.restore()
def cycleMelee(g):
    S = g.S
    own = MELEE_ORDER.filter(lambda k: meleeLv(S.sv, k) > 0)
    if own.length < 2:
        return
    S.sv.melee = own[(own.indexOf(S.sv.melee) + 1) % own.length]
    save(S)
    g.tone(560, 0.07, "triangle", 0.05)
    S.hint = None
    popText(S, S.p.x, S.p.y - 34, MELEE[S.sv.melee].name, "#0891b2")
@arrow
def _cbalda_1():
    try:
        const d = JSON.parse(localStorage.getItem(KEY))
        if (d and ((typeof(d.coins)) == "number")) and d.guns:
            if d.guns.slush:
                d.coins += 340 * (d.guns.slush or 1)
                del d.guns.slush
            if d.gun == "slush":
                d.gun = "pistol"
            d.items = d.items or {}
            d.gear = d.gear or {}
            return d
    except Exception as e:
        pass
    return {"coins": 50, "noodle": 1, "guns": {"pistol": 1}, "gun": "pistol", "bestWave": 0, "items": {}, "gear": {}}
load = _cbalda_1
@arrow
def _cbalda_2(S):
    try:
        localStorage.setItem(KEY, JSON.stringify(S.sv))
    except Exception as e:
        pass
save = _cbalda_2
@arrow
def _cbalda_3(sv):
    k = sv.melee if (MELEE[sv.melee] and (meleeLv(sv, sv.melee) > 0)) else "noodle"
    M = MELEE[k]
    lv = Math.max(1, meleeLv(sv, k))
    if k == "noodle":
        return {"k": k, "lv": lv, "dmg": 14 + ((lv - 1) * 9), "reach": 64 + ((lv - 1) * 10), "cd": 0.5 - ((lv - 1) * 0.04), "arc": M.arc, "dur": 0.2, "knock": 1}
    return {"k": k, "lv": lv, "dmg": M.dmg * (1 + (0.4 * (lv - 1))), "reach": M.reach + ((lv - 1) * 8), "cd": Math.max(0.15, M.cd * (1 - (0.07 * (lv - 1)))), "arc": M.arc, "dur": Math.max(0.12, Math.min(0.3, M.cd * 0.4)), "knock": M.knock or 1, "soak": not (not M.soak)}
noodle = _cbalda_3
@arrow
def _cbalda_4(sv, k):
    G = GUNS[k]
    lv = sv.guns[k] or 1
    return Object.assign({"k": k, "lv": lv}, G, {"dmg": G.dmg * (1 + (0.35 * (lv - 1))), "cd": G.cd * (1 - (0.08 * (lv - 1))), "tank": Math.round((G.tank * (1 + (0.25 * (lv - 1)))) * (1 + (0.1 * gearLv(sv, "bottle"))))})
gun = _cbalda_4
upCost = lambda k, lv: Math.round((Math.max(60, GUNS[k].price) * 0.45) * lv)
@arrow
def _cbalda_5(c, lv, x0, y0, x1, y1):
    if NCOL[lv - 1]:
        return NCOL[lv - 1]
    g = c.createLinearGradient(x0, y0, x1, y1)
    ["#f43f5e", "#f97316", "#fcd34d", "#34d399", "#22d3ee"].forEach(lambda col, i: g.addColorStop(i / 4, col))
    return g
noodleFill = _cbalda_5
BOOTH = {"x": 380, "y": 96, "w": 200, "h": 74}
DUM0 = {"x": 250, "y": 340}
POOL = {"x": 30, "y": 390, "w": 300, "h": 120}
# three shops along the top of the plaza, and the dive pool in the bottom-left corner
BOOTHS = [{"id": "snack", "x": 60, "y": 96, "w": 190, "h": 74, "name": "SNACK BAR", "col": "#f43f5e", "top": ["#f43f5e", "#fff"]}, Object.assign({"id": "guns", "name": "COACH WAVE'S SHOP", "col": "#f97316", "top": ["#f97316", "#fff"]}, BOOTH), {"id": "locker", "x": 710, "y": 96, "w": 190, "h": 74, "name": "LIFEGUARD LOCKER", "col": "#8b5cf6", "top": ["#8b5cf6", "#fff"]}]
REST = {"x": 560, "y": 400, "w": 190, "h": 90}
CABS = [{"k": "snake", "n": "SNAKE", "col": "#22c55e"}, {"k": "invaders", "n": "INVADERS", "col": "#22d3ee"}, {"k": "breakout", "n": "BREAKOUT", "col": "#fb923c"}, {"k": "runner", "n": "RUNNER", "col": "#3b82f6"}, {"k": "pong", "n": "PONG", "col": "#f472b6"}].map(lambda q, i: Object.assign(q, {"x": 100 + (i * 172), "y": 96, "w": 120, "h": 96}))
nearDoor = lambda S: (((S.p.x > (REST.x - 20)) and (S.p.x < ((REST.x + REST.w) + 20))) and (S.p.y > (REST.y - 30))) and (S.p.y < ((REST.y + REST.h) + 30))
nearCab = lambda S: CABS.find(lambda q: Math.hypot(S.p.x - (q.x + (q.w / 2)), S.p.y - ((q.y + q.h) + 20)) < 80) or None
SHOPNAME = {"guns": "Coach Wave's Shop", "snack": "Snack Bar", "locker": "Lifeguard Locker"}
ITEMS = {"lemonade": {"name": "Lemonade", "desc": "Press Z in a fight: heal 60 health.", "price": 30, "col": "#fde047"}, "icepop": {"name": "Ice Pop", "desc": "Press X: 20 seconds of 50% more damage.", "price": 60, "col": "#f43f5e"}, "drink": {"name": "Sports Drink", "desc": "Press C: 20 seconds of 35% more speed.", "price": 50, "col": "#22d3ee"}}
GEAR = {"hp": {"name": "Life Vest", "desc": "+20 max health for each level.", "costs": [80, 140, 220, 320, 460], "col": "#f97316"}, "fins": {"name": "Swim Fins", "desc": "+7% walking speed for each level.", "costs": [70, 130, 200, 300, 440], "col": "#22d3ee"}, "tankup": {"name": "Big Tank", "desc": "Your water refills 12% faster for each level.", "costs": [90, 150, 230, 330, 480], "col": "#38bdf8"}, "goggles": {"name": "Swim Goggles", "desc": "+8% damage for each level.", "costs": [110, 180, 270, 390, 560], "col": "#60a5fa"}, "cap": {"name": "Swim Cap", "desc": "Take 6% less damage for each level.", "costs": [100, 170, 260, 380, 540], "col": "#a78bfa"}, "sunscreen": {"name": "Sunscreen", "desc": "Stay safe a little longer after a hit.", "costs": [90, 150, 230, 340, 490], "col": "#fbbf24"}, "towel": {"name": "Beach Towel", "desc": "Dry off: slowly heal during fights.", "costs": [120, 200, 300, 430, 600], "col": "#fb7185"}, "bottle": {"name": "Water Bottle", "desc": "Your guns hold 10% more water for each level.", "costs": [100, 170, 260, 380, 540], "col": "#2dd4bf"}, "luck": {"name": "Lucky Coin", "desc": "+12% coins from rivals for each level.", "costs": [100, 170, 260, 380, 540], "col": "#fbbf24"}}
gearLv = lambda sv, k: (sv.gear and sv.gear[k]) or 0
def newState():
    sv = load()
    if not sv.melee:
        sv.melee = "noodle"
    if not sv.melees:
        sv.melees = {}
    if not sv.guns[sv.gun]:
        sv.gun = "pistol"
    S = {"sv": sv, "scene": "hub", "p": {"x": 160, "y": 300, "hp": 100 + (20 * gearLv(sv, "hp")), "max": 100 + (20 * gearLv(sv, "hp")), "inv": 0, "tank": 0, "cdG": 0, "cdN": 0, "swing": 0, "sa": 0, "face": 1, "step": 0, "regenT": 0, "show": 0}, "md": False, "shop": False, "tab": 0, "ui": [], "en": [], "es": [], "bal": [], "ps": [], "ring": [], "mines": [], "tur": [], "whirls": [], "page": 0, "shopKind": "guns", "buff": {"dmg": 0, "speed": 0}, "diveCd": 0, "dv": None, "pops": [], "wave": 0, "q": [], "qt": 0, "state": "fight", "dummy": {"x": DUM0.x, "y": DUM0.y, "hit": 0}, "ban": 0, "bt": 0, "swingReq": False, "hitSet": None, "runCoins": 0, "hint": ""}
    S.p.tank = gun(sv, sv.gun).tank
    return S
popText = lambda S, x, y, t, col: S.pops.push({"x": x, "y": y, "t": String(t), "col": col or "#0c2f3f", "life": 0.9})
def coins(g, n):
    S = g.S
    n = Math.round(n * (1 + (0.12 * gearLv(S.sv, "luck"))))
    S.sv.coins += n
    S.runCoins += n
def hurt(g, dmg):
    S = g.S
    p = S.p
    if (p.inv > 0) or (S.scene != "arena"):
        return
    dmg *= 1 - (0.06 * gearLv(S.sv, "cap"))
    p.hp -= dmg
    p.inv = 0.55 + (0.12 * gearLv(S.sv, "sunscreen"))
    g.shake = 0.2
    popText(S, p.x, p.y - 26, "-" + Math.round(dmg), "#f97316")
    g.tone(180, 0.2, "sawtooth", 0.06)
    g.burst(p.x, p.y, 10, ["#fff", "#22d3ee"], 240)
    if p.hp <= 0:
        save(S)
        g.over((("You were soaked on wave " + S.wave) + "!  Coins earned: ") + S.runCoins)
def hitEnemy(g, e, dmg, kx, ky):
    S = g.S
    if e.dead:
        return
    if S.buff.dmg > 0:
        dmg *= 1.5
    dmg *= 1 + (0.08 * gearLv(S.sv, "goggles"))
    e.hp -= dmg
    e.flash = 0.12
    e.kx += kx or 0
    e.ky += ky or 0
    popText(S, e.x, (e.y - e.r) - 8, Math.round(dmg), "#0891b2")
    if e.hp <= 0:
        e.dead = True
        coins(g, e.reward)
        g.burst(e.x, e.y, 18, [e.col, "#fff", "#22d3ee"], 320)
        g.tone(620, 0.12, "triangle", 0.06)
        popText(S, e.x, e.y - 30, "+" + e.reward, "#f97316")
def hitDummy(g, dmg):
    S = g.S
    S.dummy.hit = 0.15
    popText(S, S.dummy.x + rnd(-14, 14), S.dummy.y - 46, Math.round(dmg), "#0891b2")
    g.tone(420, 0.05, "triangle", 0.04)
ETYPE = {"kid": {"r": 16, "hp": 30, "sp": 86, "col": "#fb923c", "reward": 6}, "soaker": {"r": 16, "hp": 40, "sp": 100, "col": "#22d3ee", "reward": 9}, "bruiser": {"r": 25, "hp": 120, "sp": 122, "col": "#0e7490", "reward": 18}, "captain": {"r": 34, "hp": 520, "sp": 70, "col": "#f97316", "reward": 120}}
def startWave(g, n):
    S = g.S
    S.scene = "arena"
    S.wave = n
    S.en = []
    S.es = []
    S.bal = []
    S.ps = []
    S.ring = []
    S.mines = []
    S.tur = []
    S.whirls = []
    S.pud = []
    S.state = "fight"
    S.p.x = W / 2
    S.p.y = (H / 2) + 60
    S.p.inv = 1
    S.q = []
    kids = 2 + n
    sk = Math.floor(n / 2) + (1 if (n >= 2) else 0)
    br = Math.floor((n - 1) / 3) if (n >= 4) else 0
    cfor let i = 0; i < kids; i += 1:
        S.q.push("kid")
    cfor let i = 0; i < sk; i += 1:
        S.q.push("soaker")
    cfor let i = 0; i < br; i += 1:
        S.q.push("bruiser")
    if (n % 5) == 0:
        S.q.push("captain")
    S.q.sort(lambda: Math.random() - 0.5)
    S.qt = 0.6
    S.ban = 2.2
    S.bt = "Wave " + n
    g.score = Math.max(g.score, n)
    S.sv.bestWave = Math.max(S.sv.bestWave or 0, n)
    save(S)
    g.tone(440, 0.2, "triangle", 0.06)
def spawn(S, type):
    T = ETYPE[type]
    s = Math.floor(Math.random() * 4)
    x = 30 if (s == 0) else ((W - 30) if (s == 1) else rnd(60, W - 60))
    y = 80 if (s == 2) else ((H - 30) if (s == 3) else rnd(100, H - 60))
    m = 1 + ((S.wave - 1) * 0.12)
    S.en.push({"type": type, "x": x, "y": y, "r": T.r, "hp": T.hp * m, "max": T.hp * m, "sp": T.sp, "col": T.col, "reward": T.reward, "t": rnd(0.8, 2.2), "kx": 0, "ky": 0, "flash": 0, "burst": 0, "cd": 0, "dead": False, "rt": 4})
def toHub(g):
    S = g.S
    S.scene = "hub"
    S.p.hp = S.p.max
    S.p.x = 850
    S.p.y = 300
    S.p.tank = gun(S.sv, S.sv.gun).tank
    S.en = []
    S.es = []
    S.bal = []
    S.ps = []
    S.ring = []
    S.mines = []
    S.tur = []
    S.whirls = []
    S.pud = []
    save(S)
    g.say("Back in the plaza", 1)
def selectGun(g, k):
    S = g.S
    if not S.sv.guns[k]:
        return
    S.sv.gun = k
    S.p.tank = Math.min(S.p.tank, gun(S.sv, k).tank)
    save(S)
    g.tone(520, 0.06, "triangle", 0.05)
def swing(g):
    S = g.S
    p = S.p
    N = noodle(S.sv)
    if (p.cdN > 0) or S.shop:
        return
    p.cdN = N.cd
    p.swing = N.dur
    p.sdur = N.dur
    S.hitSet = new Set()
    p.sa = Math.atan2((g.mouse.y if g.mouse else p.y) - p.y, (g.mouse.x if g.mouse else p.x) - p.x)
    g.tone(250 + (N.lv * 30), 0.12, "sawtooth", 0.04)
@arrow
def _cbalda_6(S, x, y):
    b = None
    bd = 1e9
    for e in S.en:
        if not e.dead:
            const d = Math.hypot(e.x - x, e.y - y)
            if d < bd:
                bd = d
                b = e
    return b
nearestEnemy = _cbalda_6
def fireSpecial(g, G, a, m):
    S = g.S
    p = S.p
    cs = Math.cos(a)
    sn = Math.sin(a)
    md = Math.hypot(m.x - p.x, m.y - p.y)
    d = Math.min(G.range, md)
    switch G.mode:
        case "bubble":
            cfor let i = 0; i < 2; i += 1:
                const b = (a + (0.2 if i else (-0.2))) + rnd(-0.04, 0.04)
                S.ps.push({"kind": "bubble", "x": p.x + (Math.cos(b) * 22), "y": p.y + (Math.sin(b) * 22), "bx": Math.cos(b) * G.spd, "by": Math.sin(b) * G.spd, "a": b, "ph": rnd(0, 6), "dmg": G.dmg, "life": G.range / G.spd, "r": 15, "pierce": 4, "hit": new Map(), "col": G.col})
            g.tone(760, 0.12, "sine", 0.04)
            break
        case "whirl":
            S.ps.push({"kind": "whirl", "x": p.x + (cs * 20), "y": p.y + (sn * 20), "vx": cs * G.spd, "vy": sn * G.spd, "dmg": G.dmg, "life": G.range / G.spd, "r": 9, "ph": 0, "col": G.col})
            g.tone(260, 0.16, "sine", 0.05)
            break
        case "boom":
            S.ps.push({"kind": "boom", "x": p.x, "y": p.y, "a": a, "D": Math.max(170, d), "t": 0, "dur": 1.1, "dmg": G.dmg, "r": 14, "hit": new Set(), "col": G.col, "rot": 0})
            g.tone(520, 0.1, "square", 0.03)
            break
        case "jelly":
            S.ps.push({"kind": "jelly", "x": p.x + (cs * 20), "y": p.y + (sn * 20), "vx": cs * G.spd, "vy": sn * G.spd, "dmg": G.dmg, "life": 3.2, "r": 12, "ph": 0, "col": G.col})
            g.tone(300, 0.14, "sine", 0.05)
            break
        case "mine":
            if S.mines.length >= 4:
                S.mines.shift()
            S.mines.push({"x": p.x + (cs * d), "y": p.y + (sn * d), "arm": 0.7, "t": 0, "dmg": G.dmg, "splash": G.splash})
            g.tone(220, 0.1, "triangle", 0.05)
            break
        case "turret":
            if S.tur.length >= 2:
                S.tur.shift()
            S.tur.push({"x": p.x + (cs * d), "y": p.y + (sn * d), "t": 9, "a": 0, "fire": 0, "dmg": G.dmg})
            g.tone(420, 0.15, "triangle", 0.05)
            break
        case "balloon":
            S.ps.push({"lob": True, "puddle": True, "sx": p.x, "sy": p.y, "x": p.x, "y": p.y, "tx": p.x + (cs * d), "ty": p.y + (sn * d), "t": 0, "dur": 0.45 + (d / 1600), "dmg": G.dmg, "splash": G.splash, "col": G.col})
            g.tone(240, 0.12, "triangle", 0.05)
            break
        case "tidal":
            S.ps.push({"kind": "tidal", "x": p.x + (cs * 26), "y": p.y + (sn * 26), "vx": cs * G.spd, "vy": sn * G.spd, "a": a, "dmg": G.dmg, "life": G.range / G.spd, "w": 62, "hit": new Set(), "knock": 420, "col": G.col})
            g.shake = 0.1
            g.tone(140, 0.3, "sawtooth", 0.06)
            break
def shoot(g):
    S = g.S
    p = S.p
    G = gun(S.sv, S.sv.gun)
    if (p.cdG > 0) or S.shop:
        return
    if p.tank < G.use:
        if p.cdG <= 0:
            p.cdG = 0.3
            g.tone(120, 0.05, "square", 0.03)
            popText(S, p.x, p.y - 30, "empty", "#94a3b8")
        return
    p.tank -= G.use
    p.cdG = G.cd
    p.regenT = 0.5
    p.show = 1.2
    p.kick = 1
    m = g.mouse or {"x": p.x + 1, "y": p.y}
    a = Math.atan2(m.y - p.y, m.x - p.x)
    g.burst(p.x + (Math.cos(a) * 44), p.y + (Math.sin(a) * 44), 1 if (G.k == "hose") else 3, [G.col, "#fff"], 220 if (G.k == "tidal") else 120)
    if G.mode:
        fireSpecial(g, G, a, m)
        return
    if G.lob:
        const d = Math.min(G.range, Math.hypot(m.x - p.x, m.y - p.y))
        S.ps.push({"lob": True, "sx": p.x, "sy": p.y, "x": p.x, "y": p.y, "tx": p.x + (Math.cos(a) * d), "ty": p.y + (Math.sin(a) * d), "t": 0, "dur": 0.5 + (d / 1500), "dmg": G.dmg, "splash": G.splash})
        g.tone(200, 0.15, "triangle", 0.06)
    else:
        cfor let i = 0; i < G.n; i += 1:
            const b = a + (rnd(-1, 1) * G.spread)
            S.ps.push({"x": p.x + (Math.cos(a) * 20), "y": p.y + (Math.sin(a) * 20), "vx": Math.cos(b) * G.spd, "vy": Math.sin(b) * G.spd, "dmg": G.dmg, "life": G.range / G.spd, "col": G.col})
        g.tone(700 if (G.k == "hose") else 480, 0.04, "square", 0.025)
def explode(g, b):
    S = g.S
    if b.puddle:
        js(r"""(S.pud = S.pud || []).push({ x: b.tx, y: b.ty, t: 4.5, r: b.splash });""")
    g.burst(b.tx, b.ty, 22, ["#fb923c", "#fff", "#22d3ee"], 360)
    g.tone(150, 0.25, "sawtooth", 0.06)
    @arrow
    def _cbalda_7(e):
        d = Math.hypot(e.x - b.tx, e.y - b.ty)
        if (not e.dead) and (d < (b.splash + e.r)):
            hitEnemy(g, e, b.dmg * (1 - ((0.5 * d) / (b.splash + e.r))), ((e.x - b.tx) / (d or 1)) * 120, ((e.y - b.ty) / (d or 1)) * 120)
    S.en.forEach(_cbalda_7)
    if (S.scene == "hub") and (Math.hypot(S.dummy.x - b.tx, S.dummy.y - b.ty) < (b.splash + 26)):
        hitDummy(g, b.dmg)
def playerShots(g, dt):
    S = g.S
    p = S.p
    cfor let i = S.ps.length - 1; i >= 0; i -= 1:
        const s = S.ps[i]
        if s.lob:
            s.t += dt
            const k = Math.min(1, s.t / s.dur)
            s.x = s.sx + ((s.tx - s.sx) * k)
            s.y = (s.sy + ((s.ty - s.sy) * k)) - (Math.sin(k * Math.PI) * 90)
            if k >= 1:
                explode(g, s)
                S.ps.splice(i, 1)
            continue
        if s.kind == "boom":
            s.t += dt
            const k = s.t / s.dur
            if k >= 1:
                S.ps.splice(i, 1)
                continue
            if (k >= 0.5) and (not s.back):
                s.back = True
                s.hit = new Set()
            const f = Math.sin(k * Math.PI)
            const sw = (Math.sin((k * 2) * Math.PI) * s.D) * 0.3
            s.x = (p.x + ((Math.cos(s.a) * s.D) * f)) - (Math.sin(s.a) * sw)
            s.y = (p.y + ((Math.sin(s.a) * s.D) * f)) + (Math.cos(s.a) * sw)
            s.rot += dt * 18
        else:
            if s.kind == "whirl":
                s.ph += dt * 14
            if s.kind == "jelly":
                const e = nearestEnemy(S, s.x, s.y)
                if e:
                    const want = Math.atan2(e.y - s.y, e.x - s.x)
                    const cur = Math.atan2(s.vy, s.vx)
                    const da = clamp(Math.atan2(Math.sin(want - cur), Math.cos(want - cur)), (-4.5) * dt, 4.5 * dt)
                    const sp = Math.hypot(s.vx, s.vy)
                    s.vx = Math.cos(cur + da) * sp
                    s.vy = Math.sin(cur + da) * sp
                s.ph += dt * 10
            if s.kind == "bubble":
                s.ph += dt * 4
                s.x += (s.bx - ((Math.sin(s.a) * Math.sin(s.ph)) * 90)) * dt
                s.y += (s.by + ((Math.cos(s.a) * Math.sin(s.ph)) * 90)) * dt
            else:
                s.x += s.vx * dt
                s.y += s.vy * dt
            s.life -= dt
        let gone = (s.kind != "boom") and (((((s.life <= 0) or (s.x < 0)) or (s.x > W)) or (s.y < 0)) or (s.y > H))
        const rad = s.w if (s.kind == "tidal") else (s.r or 5)
        const many = ((s.kind == "boom") or (s.kind == "tidal")) or (s.kind == "bubble")
        if s.kind == "tidal":
            S.es = S.es.filter(lambda q: Math.hypot(q.x - s.x, q.y - s.y) > s.w)
        if (not gone) or many:
            for e in S.en:
                if e.dead or (Math.hypot(e.x - s.x, e.y - s.y) >= (e.r + rad)):
                    continue
                if s.kind == "bubble":
                    const last = s.hit.get(e)
                    if (last != undefined) and ((g.t - last) < 0.45):
                        continue
                    s.hit.set(e, g.t)
                    s.pierce -= 1
                    hitEnemy(g, e, s.dmg, s.bx * 0.04, s.by * 0.04)
                    if s.pierce <= 0:
                        gone = True
                        break
                elif s.kind == "boom":
                    if s.hit.has(e):
                        continue
                    s.hit.add(e)
                    hitEnemy(g, e, s.dmg, Math.cos(s.a) * ((-60) if s.back else 60), Math.sin(s.a) * ((-60) if s.back else 60))
                elif s.kind == "tidal":
                    if s.hit.has(e):
                        continue
                    s.hit.add(e)
                    hitEnemy(g, e, s.dmg, Math.cos(s.a) * s.knock, Math.sin(s.a) * s.knock)
                    g.shake = 0.1
                else:
                    hitEnemy(g, e, s.dmg, (s.vx or 0) * 0.05, (s.vy or 0) * 0.05)
                    if s.chill:
                        e.chill = s.chill
                    gone = True
                    break
        if S.scene == "hub":
            const dd = Math.hypot(S.dummy.x - s.x, S.dummy.y - s.y)
            if dd < (26 + (rad if many else 0)):
                if many:
                    if not s.hit.has("d"):
                        s.hit.add("d")
                        hitDummy(g, s.dmg)
                elif not gone:
                    hitDummy(g, s.dmg)
                    gone = True
        if gone and (s.kind == "whirl"):
            S.whirls.push({"x": clamp(s.x, 40, W - 40), "y": clamp(s.y, 100, H - 40), "t": 3.2, "tick": 0.3, "dmg": s.dmg})
            g.tone(180, 0.3, "sine", 0.06)
            g.burst(s.x, s.y, 14, ["#818cf8", "#fff", "#38bdf8"], 240)
        if gone:
            g.burst(s.x, s.y, 6 if (s.kind == "bubble") else 2, [s.col or "#fff", "#fff"], 140 if (s.kind == "bubble") else 90)
            S.ps.splice(i, 1)
def updateGadgets(g, dt):
    S = g.S
    cfor let i = S.mines.length - 1; i >= 0; i -= 1:
        const m = S.mines[i]
        m.t += dt
        if m.arm > 0:
            m.arm -= dt
            continue
        const near = S.en.some(lambda e: (not e.dead) and (Math.hypot(e.x - m.x, e.y - m.y) < (46 + e.r))) or ((S.scene == "hub") and (Math.hypot(S.dummy.x - m.x, S.dummy.y - m.y) < 70))
        if near or (m.t > 30):
            explode(g, {"tx": m.x, "ty": m.y, "splash": m.splash, "dmg": m.dmg})
            S.mines.splice(i, 1)
    cfor let i = S.whirls.length - 1; i >= 0; i -= 1:
        const w = S.whirls[i]
        w.t -= dt
        w.tick -= dt
        if w.t <= 0:
            g.burst(w.x, w.y, 12, ["#818cf8", "#fff"], 220)
            S.whirls.splice(i, 1)
            continue
        const tickNow = w.tick <= 0
        if tickNow:
            w.tick = 0.5
        @arrow
        def _cbalda_8(e):
            if e.dead:
                return
            dx = w.x - e.x
            dy = w.y - e.y
            d = Math.hypot(dx, dy) or 1
            if d < (170 + e.r):
                const pull = 150 * (1 - Math.min(0.85, d / 230))
                if d > 14:
                    e.x += ((dx / d) * pull) * dt
                    e.y += ((dy / d) * pull) * dt
                if tickNow and (d < (100 + e.r)):
                    hitEnemy(g, e, w.dmg, 0, 0)
        S.en.forEach(_cbalda_8)
        @arrow
        def _cbalda_9(q):
            dx = w.x - q.x
            dy = w.y - q.y
            d = Math.hypot(dx, dy) or 1
            if d < 150:
                q.x += ((dx / d) * 160) * dt
                q.y += ((dy / d) * 160) * dt
                if d < 20:
                    return False
            return True
        S.es = S.es.filter(_cbalda_9)
        if (tickNow and (S.scene == "hub")) and (Math.hypot(S.dummy.x - w.x, S.dummy.y - w.y) < 100):
            hitDummy(g, w.dmg)
    cfor let i = S.tur.length - 1; i >= 0; i -= 1:
        const q = S.tur[i]
        q.t -= dt
        q.a += 2.4 * dt
        q.fire -= dt
        if q.t <= 0:
            g.burst(q.x, q.y, 10, ["#34d399", "#fff"], 200)
            S.tur.splice(i, 1)
            continue
        if q.fire <= 0:
            q.fire = 0.09
            cfor let k = 0; k < 2; k += 1:
                const b = q.a + (k * Math.PI)
                S.ps.push({"x": q.x + (Math.cos(b) * 16), "y": q.y + (Math.sin(b) * 16), "vx": Math.cos(b) * 520, "vy": Math.sin(b) * 520, "dmg": q.dmg, "life": 0.5, "col": "#38bdf8"})
nearBooth = lambda S: BOOTHS.find(lambda b: Math.hypot(S.p.x - (b.x + (b.w / 2)), S.p.y - (b.y + b.h)) < 120) or None
poolSpot = lambda S: (((S.p.x > (POOL.x - 10)) and (S.p.x < ((POOL.x + POOL.w) + 10))) and (S.p.y > (POOL.y - 34))) and (S.p.y < ((POOL.y + POOL.h) + 10))
def useItem(g, k):
    S = g.S
    p = S.p
    sv = S.sv
    if (S.scene != "arena") or (not (sv.items[k] > 0)):
        return
    if k == "lemonade":
        if p.hp >= p.max:
            return
        p.hp = Math.min(p.max, p.hp + 60)
        popText(S, p.x, p.y - 28, "+60", "#16a34a")
        g.burst(p.x, p.y, 10, ["#fde047", "#fff"], 200)
    elif k == "icepop":
        S.buff.dmg = 20
        popText(S, p.x, p.y - 28, "power!", "#f43f5e")
        g.burst(p.x, p.y, 10, ["#f43f5e", "#fff"], 200)
    else:
        S.buff.speed = 20
        popText(S, p.x, p.y - 28, "speed!", "#0891b2")
        g.burst(p.x, p.y, 10, ["#22d3ee", "#fff"], 200)
    sv.items[k] -= 1
    save(S)
    g.tone(700, 0.15, "triangle", 0.06)
def startArc(g, k):
    S = g.S
    S.arc = {"k": k, "game": PoolRetro.make(k), "P": {}, "paid": False, "scale": 4}
    S.md = False
    g.tone(520, 0.12, "square", 0.04)
def updateArc(g, dt):
    S = g.S
    a = S.arc
    K = g.keys
    h = {"left": K.ArrowLeft or K.a, "right": K.ArrowRight or K.d, "up": K.ArrowUp or K.w, "down": K.ArrowDown or K.s, "fire": K[" "]}
    a.game.update(Math.min(dt, 0.05), h, a.P)
    a.P = {}
    if a.game.over and (not a.paid):
        a.paid = True
        const r = a.game.reward()
        if r > 0:
            S.sv.coins += r
            save(S)
            popText(S, 480, 90, ("+" + r) + " coins", "#f97316")
        g.tone(200, 0.4, "square", 0.05)
def drawArc(g):
    c = g.c
    S = g.S
    a = S.arc
    sc = 3.5
    ox = (W - (PoolRetro.W * sc)) / 2
    oy = 64
    c.fillStyle = "#1e1b4b"
    c.fillRect(0, 0, W, H)
    c.fillStyle = "#312e81"
    g.rr(ox - 34, oy - 52, (PoolRetro.W * sc) + 68, (PoolRetro.H * sc) + 130, 30)
    c.fill()
    c.fillStyle = "#0b1020"
    g.rr(ox - 12, oy - 12, (PoolRetro.W * sc) + 24, (PoolRetro.H * sc) + 24, 12)
    c.fill()
    c.textAlign = "center"
    c.fillStyle = "#fde047"
    c.font = g.font(700, 22)
    c.fillText(a.game.title, W / 2, oy - 24)
    c.save()
    c.imageSmoothingEnabled = False
    c.translate(ox, oy)
    c.scale(sc, sc)
    c.beginPath()
    c.rect(0, 0, PoolRetro.W, PoolRetro.H)
    c.clip()
    a.game.draw(c)
    c.restore()
    c.textAlign = "center"
    c.fillStyle = "#c7d2fe"
    c.font = "600 14px Inter, system-ui, sans-serif"
    c.fillText(a.game.help, W / 2, (oy + (PoolRetro.H * sc)) + 42)
    c.fillStyle = "#a5b4fc"
    c.fillText("R restarts  ·  E leaves the cabinet  ·  coins are paid when the game ends", W / 2, (oy + (PoolRetro.H * sc)) + 64)
def drawRest(g):
    c = g.c
    S = g.S
    t = g.t
    c.fillStyle = "#4c1d95"
    c.fillRect(0, 0, W, H)
    c.fillStyle = "#3b0f7a"
    c.fillRect(0, 0, W, 210)
    cfor let i = 0; i < 16; i += 1:
        c.fillStyle = "#5b21b6" if (i % 2) else "#4c1d95"
        c.fillRect(i * 60, 210, 60, 330)
    c.fillStyle = "#7c3aed"
    cfor let i = 0; i < 24; i += 1:
        c.fillStyle = ("hsl(" + (((i * 40) + (t * 40)) % 360)) + ",90%,65%)"
        c.beginPath()
        c.arc(20 + (i * 40), 18, 5, 0, 7)
        c.fill()
    c.textAlign = "center"
    c.fillStyle = "#fde68a"
    c.font = g.font(700, 22)
    c.fillText("RESTING ROOM", W / 2, 52)
    @arrow
    def _cbalda_10(q):
        c.fillStyle = "rgba(0,0,0,.3)"
        g.rr(q.x + 5, q.y + 8, q.w, q.h, 12)
        c.fill()
        c.fillStyle = q.col
        g.rr(q.x, q.y, q.w, q.h, 12)
        c.fill()
        c.fillStyle = "#0b1020"
        g.rr(q.x + 12, q.y + 10, q.w - 24, 46, 6)
        c.fill()
        lit = Math.floor((t * 2) + q.x) % 2
        c.fillStyle = q.col if lit else "#fff"
        c.font = g.font(700, 11)
        c.fillText(q.n, q.x + (q.w / 2), q.y + 38)
        c.fillStyle = "#fff"
        c.beginPath()
        c.arc(q.x + 38, q.y + 76, 7, 0, 7)
        c.fill()
        c.fillStyle = "#ef4444"
        c.beginPath()
        c.arc(q.x + 82, q.y + 74, 5, 0, 7)
        c.arc(q.x + 96, q.y + 80, 5, 0, 7)
        c.fill()
    CABS.forEach(_cbalda_10)
    # couches, a rug, a plant
    c.fillStyle = "#7c3aed"
    g.rr(120, 330, 330, 60, 24)
    c.fill()
    c.fillStyle = "#a78bfa"
    g.rr(132, 318, 306, 34, 16)
    c.fill()
    c.fillStyle = "#6d28d9"
    g.rr(520, 300, 250, 130, 30)
    c.fill()
    c.fillStyle = "#c4b5fd"
    c.font = g.font(700, 13)
    c.fillText("take a rest!", 645, 370)
    c.fillStyle = "#16a34a"
    c.beginPath()
    c.arc(880, 330, 26, 0, 7)
    c.arc(860, 310, 20, 0, 7)
    c.arc(900, 308, 20, 0, 7)
    c.fill()
    c.fillStyle = "#92400e"
    g.rr(862, 344, 36, 34, 6)
    c.fill()
    c.fillStyle = "#f97316"
    g.rr((W / 2) - 60, H - 40, 120, 40, 12)
    c.fill()
    c.fillStyle = "#fff"
    c.font = g.font(700, 14)
    c.fillText("EXIT", W / 2, H - 14)
    person(c, S.p.x, S.p.y, "#0891b2", S.p.face or 1, 16, S.p.step)
    c.textAlign = "center"
    c.fillStyle = "#fde68a"
    c.font = g.font(700, 15)
    c.fillText(S.hint or "", W / 2, H - 52)
    c.textAlign = "right"
    c.fillStyle = "#fde047"
    c.font = g.font(700, 24)
    c.fillText(S.sv.coins + " coins", W - 24, 36)
def startDive(g):
    S = g.S
    if S.diveCd > 0:
        return
    coinsL = []
    cfor let i = 0; i < 11; i += 1:
        coinsL.push({"x": rnd(60, W - 60), "y": rnd(110, H - 60), "v": 2, "r": 11, "ph": rnd(0, 6)})
    coinsL.push({"x": rnd(120, W - 120), "y": rnd(150, H - 100), "v": 15, "r": 20, "ph": 0, "chest": True})
    jel = []
    cfor let i = 0; i < 3; i += 1:
        jel.push({"x": rnd(200, W - 80), "y": rnd(120, H - 80), "vx": rnd(-1, 1) * 70, "vy": rnd(-1, 1) * 70, "ph": rnd(0, 6), "hit": 0})
    S.dv = {"t": 20, "px": 120, "py": 330, "face": 1, "coins": coinsL, "jel": jel, "got": 0, "stun": 0, "exit": False, "step": 0}
    S.scene = "dive"
    S.md = False
    g.tone(380, 0.25, "sine", 0.06)
def endDive(g):
    S = g.S
    d = S.dv
    S.sv.coins += d.got
    save(S)
    S.scene = "hub"
    S.p.x = 190
    S.p.y = 372
    S.diveCd = 15
    S.dv = None
    g.tone(880, 0.25, "sine", 0.07)
    popText(S, S.p.x, S.p.y - 34, (("+" + d.got) + " coins!") if d.got else "no coins this time", "#f97316")
    if d.got:
        g.burst(S.p.x, S.p.y, 18, ["#fbbf24", "#fff", "#22d3ee"], 300)
def updateDive(g, dt):
    S = g.S
    d = S.dv
    d.t -= dt
    d.stun = Math.max(0, d.stun - dt)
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
    if not d.stun:
        const l = Math.hypot(ax, ay) or 1
        const sp = 190 * (1 + (0.07 * gearLv(S.sv, "fins")))
        d.px = clamp(d.px + (((ax / l) * sp) * dt), 24, W - 24)
        d.py = clamp(d.py + (((ay / l) * sp) * dt), 100, H - 24)
        if ax or ay:
            d.step += dt * 8
            if ax:
                d.face = 1 if (ax > 0) else (-1)
    cfor let i = d.coins.length - 1; i >= 0; i -= 1:
        const c0 = d.coins[i]
        c0.ph += dt * 4
        if Math.hypot(c0.x - d.px, c0.y - d.py) < (c0.r + 18):
            d.got += c0.v
            popText(S, c0.x, c0.y - 14, "+" + c0.v, "#f97316")
            g.tone(880 if c0.chest else 1040, 0.08, "triangle", 0.05)
            g.burst(c0.x, c0.y, 14 if c0.chest else 5, ["#fbbf24", "#fff"], 180)
            d.coins.splice(i, 1)
    @arrow
    def _cbalda_11(j):
        j.ph += dt * 3
        j.hit = Math.max(0, j.hit - dt)
        j.x += j.vx * dt
        j.y += (j.vy * dt) + ((Math.sin(j.ph) * 20) * dt)
        if (j.x < 40) or (j.x > (W - 40)):
            j.vx = -j.vx
        if (j.y < 110) or (j.y > (H - 40)):
            j.vy = -j.vy
        if ((not d.stun) and (j.hit <= 0)) and (Math.hypot(j.x - d.px, j.y - d.py) < 38):
            j.hit = 1.2
            d.stun = 0.8
            const lose = Math.min(2, d.got)
            d.got -= lose
            popText(S, d.px, d.py - 26, ("-" + lose) if lose else "zap!", "#f43f5e")
            g.tone(160, 0.25, "sawtooth", 0.06)
            g.shake = 0.15
            g.burst(d.px, d.py, 10, ["#f472b6", "#fff"], 220)
    d.jel.forEach(_cbalda_11)
    if ((d.t <= 0) or d.exit) or (not d.coins.length):
        endDive(g)
def drawDive(g):
    c = g.c
    S = g.S
    d = S.dv
    t = g.t
    if not d:
        return
    gr = c.createLinearGradient(0, 0, 0, H)
    gr.addColorStop(0, "#9be8f5")
    gr.addColorStop(1, "#0a86ad")
    c.fillStyle = gr
    c.fillRect(0, 0, W, H)
    c.fillStyle = "rgba(255,255,255,.10)"
    cfor let k = 0; k < 6; k += 1:
        c.beginPath()
        c.moveTo((k * 170) + (Math.sin(t + k) * 30), 70)
        c.lineTo(((k * 170) + 90) + (Math.sin(t + k) * 30), 70)
        c.lineTo((k * 170) - 20, H)
        c.lineTo((k * 170) - 160, H)
        c.fill()
    c.fillStyle = "rgba(253,230,138,.55)"
    c.fillRect(0, H - 22, W, 22)
    c.fillStyle = "rgba(255,255,255,.55)"
    cfor let i = 0; i < 30; i += 1:
        const x = (i * 97) % W
        const y = H - (((t * 40) + (i * 53)) % (H - 70))
        c.beginPath()
        c.arc(x, y, 2 + (i % 3), 0, 7)
        c.fill()
    @arrow
    def _cbalda_12(q):
        bob = Math.sin(q.ph) * 3
        if q.chest:
            c.fillStyle = "#92400e"
            g.rr(q.x - 22, (q.y - 14) + bob, 44, 28, 6)
            c.fill()
            c.fillStyle = "#fbbf24"
            c.fillRect(q.x - 22, (q.y - 4) + bob, 44, 5)
            c.fillStyle = "#fde047"
            g.rr(q.x - 5, (q.y - 7) + bob, 10, 12, 3)
            c.fill()
        else:
            c.fillStyle = "#fbbf24"
            c.beginPath()
            c.ellipse(q.x, q.y + bob, q.r, q.r, 0, 0, 7)
            c.fill()
            c.strokeStyle = "#f59e0b"
            c.lineWidth = 3
            c.stroke()
            c.fillStyle = "rgba(255,255,255,.6)"
            c.beginPath()
            c.arc(q.x - 3, (q.y - 3) + bob, 3, 0, 7)
            c.fill()
    d.coins.forEach(_cbalda_12)
    @arrow
    def _cbalda_13(j):
        w = Math.sin(j.ph) * 3
        c.strokeStyle = "rgba(249,168,212,.9)"
        c.lineWidth = 3
        c.lineCap = "round"
        cfor let k = -2; k <= 2; k += 1:
            c.beginPath()
            c.moveTo(j.x + (k * 6), j.y + 8)
            c.quadraticCurveTo((j.x + (k * 6)) + w, j.y + 22, (j.x + (k * 6)) - w, j.y + 36)
            c.stroke()
        c.fillStyle = "#fff" if (j.hit > 0) else "#f472b6"
        c.beginPath()
        c.arc(j.x, j.y, 20, Math.PI, 0)
        c.lineTo(j.x + 20, j.y + 8)
        c.lineTo(j.x - 20, j.y + 8)
        c.closePath()
        c.fill()
        c.fillStyle = "rgba(255,255,255,.6)"
        c.beginPath()
        c.arc(j.x - 7, j.y - 8, 4, 0, 7)
        c.fill()
    d.jel.forEach(_cbalda_13)
    if not ((d.stun > 0) and (Math.floor(t * 14) % 2)):
        person(c, d.px, d.py, "#0891b2", d.face, 16, d.step)
    c.fillStyle = "rgba(15,23,42,.18)"
    g.rr(300, 26, 360, 14, 7)
    c.fill()
    c.fillStyle = "#f97316"
    g.rr(300, 26, Math.max(8, 360 * clamp(d.t / 20, 0, 1)), 14, 7)
    c.fill()
    c.textAlign = "center"
    c.fillStyle = "#fff"
    c.font = g.font(700, 18)
    c.fillText(("DIVE!  " + Math.ceil(d.t)) + "s", 480, 62)
    c.textAlign = "right"
    c.fillStyle = "#fff"
    c.font = g.font(700, 30)
    c.fillText(d.got + " coins", W - 24, 52)
    c.textAlign = "left"
    c.font = "600 13px Inter, system-ui, sans-serif"
    c.fillStyle = "rgba(255,255,255,.9)"
    c.fillText("Swim with WASD or the arrows  ·  grab coins and the chest  ·  dodge the jellyfish  ·  E to surface", 24, H - 34)
def update(g, dt):
    S = g.S
    p = S.p
    m = g.mouse
    S.p.cdG = Math.max(0, p.cdG - dt)
    p.cdN = Math.max(0, p.cdN - dt)
    p.swing = Math.max(0, p.swing - dt)
    p.inv = Math.max(0, p.inv - dt)
    p.show = Math.max(0, p.show - dt)
    p.kick = Math.max(0, (p.kick or 0) - (dt * 6))
    js(r"""S.bt && (S.ban = Math.max(0, S.ban - dt));""")
    S.dummy.hit = Math.max(0, S.dummy.hit - dt)
    p.regenT = Math.max(0, p.regenT - dt)
    if (S.scene == "arena") and (gearLv(S.sv, "towel") > 0):
        p.hp = Math.min(p.max, p.hp + ((0.5 * gearLv(S.sv, "towel")) * dt))
    G = gun(S.sv, S.sv.gun)
    if p.regenT <= 0:
        p.tank = Math.min(G.tank, p.tank + ((G.regen * (1 + (0.12 * gearLv(S.sv, "tankup")))) * dt))
    p.tank = Math.min(p.tank, G.tank)
    @arrow
    def _cbalda_14(q):
        q.life -= dt
        q.y -= 30 * dt
    S.pops.forEach(_cbalda_14)
    S.pops = S.pops.filter(lambda q: q.life > 0)
    S.diveCd = Math.max(0, (S.diveCd or 0) - dt)
    S.buff.dmg = Math.max(0, S.buff.dmg - dt)
    S.buff.speed = Math.max(0, S.buff.speed - dt)
    if S.shop:
        return
    if S.scene == "dive":
        updateDive(g, dt)
        return
    if S.arc:
        updateArc(g, dt)
        return
    # walking (and nothing else moves the player)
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
    l = Math.hypot(ax, ay) or 1
    spdMul = (1 + (0.07 * gearLv(S.sv, "fins"))) * (1.35 if (S.buff.speed > 0) else 1)
    ax = (((ax / l) * 215) * spdMul) * dt
    ay = (((ay / l) * 215) * spdMul) * dt
    if ax or ay:
        p.step += 0.3
    if m:
        p.face = 1 if (m.x >= p.x) else (-1)
    blocked = lambda x, y: (((S.scene == "rest") and CABS.some(lambda b: (((x > (b.x - 14)) and (x < ((b.x + b.w) + 14))) and (y > (b.y - 14))) and (y < ((b.y + b.h) + 14)))) or ((S.scene == "hub") and (((((x > REST.x) and (x < (REST.x + REST.w))) and (y > REST.y)) and (y < ((REST.y + REST.h) - 20))) or False))) or ((S.scene == "hub") and BOOTHS.some(lambda b: (((x > (b.x - 14)) and (x < ((b.x + b.w) + 14))) and (y > (b.y - 14))) and (y < ((b.y + b.h) + 14))))
    if not blocked(p.x + ax, p.y):
        p.x = clamp(p.x + ax, 18, W - 18)
    if not blocked(p.x, p.y + ay):
        p.y = clamp(p.y + ay, 90 if (S.scene == "hub") else 80, H - 18)
    if S.md:
        shoot(g)
    if S.swingReq:
        swing(g)
        S.swingReq = False
    a = p.sa
    # the noodle: slap everything in a wide arc, and swat enemy shots out of the air
    if p.swing > 0:
        if not S.hitSet:
            S.hitSet = new Set()
        const N = noodle(S.sv)
        @arrow
        def _cbalda_15(e):
            if e.dead or S.hitSet.has(e):
                return
            d = Math.hypot(e.x - p.x, e.y - p.y)
            if (d < (N.reach + e.r)) and (Math.abs(Math.atan2(Math.sin(Math.atan2(e.y - p.y, e.x - p.x) - a), Math.cos(Math.atan2(e.y - p.y, e.x - p.x) - a))) < (N.arc / 2)):
                S.hitSet.add(e)
                hitEnemy(g, e, N.dmg, (Math.cos(a) * 230) * N.knock, (Math.sin(a) * 230) * N.knock)
                if N.soak:
                    e.chill = Math.max(e.chill or 0, 2)
                g.shake = 0.08
        S.en.forEach(_cbalda_15)
        @arrow
        def _cbalda_16(s):
            d = Math.hypot(s.x - p.x, s.y - p.y)
            if (d < (N.reach + 10)) and (Math.abs(Math.atan2(Math.sin(Math.atan2(s.y - p.y, s.x - p.x) - a), Math.cos(Math.atan2(s.y - p.y, s.x - p.x) - a))) < ((N.arc / 2) + 0.1)):
                g.burst(s.x, s.y, 5, ["#fff", "#22d3ee"], 160)
                return False
            return True
        S.es = S.es.filter(_cbalda_16)
        if ((S.scene == "hub") and (not S.hitSet.has("d"))) and (Math.hypot(S.dummy.x - p.x, S.dummy.y - p.y) < (N.reach + 26)):
            S.hitSet.add("d")
            hitDummy(g, N.dmg)
    # player shots, mines and turrets
    playerShots(g, dt)
    updateGadgets(g, dt)
    if S.scene == "rest":
        const q = nearCab(S)
        S.hint = ("Press E: play " + q.n) if q else ("Press E: back to the plaza" if (S.p.y > (H - 70)) else "Walk up to a cabinet")
        return
    if S.scene == "rest":
        const q = nearCab(S)
        S.hint = ("Press E: play " + q.n) if q else ("Press E: back to the plaza" if (S.p.y > (H - 70)) else "Walk up to a cabinet")
        return
    if S.scene == "hub":
        const nb = nearBooth(S)
        const inPool = poolSpot(S)
        S.hint = "Press E: Resting Room (retro games!)" if nearDoor(S) else (("Press E: " + SHOPNAME[nb.id]) if nb else (((("The pool is resting (" + Math.ceil(S.diveCd)) + "s)") if (S.diveCd > 0) else "Press E to dive for coins!") if inPool else ("Walk into the gate to fight" if (p.x > 760) else "")))
        if (p.x > 912) and (Math.abs(p.y - 270) < 60):
            startWave(g, 1)
        return
    # ---- the arena
    if S.q.length:
        S.qt -= dt
        if S.qt <= 0:
            spawn(S, S.q.shift())
            S.qt = 0.65
    @arrow
    def _cbalda_17(q):
        q.t -= dt
        @arrow
        def _cbalda_18(e):
            if (not e.dead) and (Math.hypot(e.x - q.x, e.y - q.y) < (q.r + (e.r * 0.5))):
                e.chill = Math.max(e.chill or 0, 0.25)
        S.en.forEach(_cbalda_18)
    (S.pud or []).forEach(_cbalda_17)
    S.pud = (S.pud or []).filter(lambda q: q.t > 0)
    @arrow
    def _cbalda_19(e):
        if e.dead:
            return
        e.chill = Math.max(0, (e.chill or 0) - dt)
        sp0 = e.sp
        if e.chill > 0:
            e.sp = sp0 * 0.45
        e.flash = Math.max(0, e.flash - dt)
        e.x += e.kx * dt
        e.y += e.ky * dt
        f = Math.pow(0.02, dt)
        e.kx *= f
        e.ky *= f
        e.x = clamp(e.x, 20, W - 20)
        e.y = clamp(e.y, 78, H - 20)
        dx = p.x - e.x
        dy = p.y - e.y
        d = Math.hypot(dx, dy) or 1
        ux = dx / d
        uy = dy / d
        e.t -= dt
        e.cd = Math.max(0, e.cd - dt)
        if e.type == "kid":
            if d > 270:
                e.x += (ux * e.sp) * dt
                e.y += (uy * e.sp) * dt
            elif d < 170:
                e.x -= ((ux * e.sp) * 0.7) * dt
                e.y -= ((uy * e.sp) * 0.7) * dt
            else:
                e.x += (((-uy) * e.sp) * 0.4) * dt
                e.y += ((ux * e.sp) * 0.4) * dt
            if (e.t <= 0) and (d < 520):
                e.t = rnd(2.4, 3.4)
                S.bal.push({"sx": e.x, "sy": e.y, "tx": p.x, "ty": p.y, "t": 0, "dur": 1, "r": 46, "dmg": 12})
        elif e.type == "soaker":
            if d > 250:
                e.x += (ux * e.sp) * dt
                e.y += (uy * e.sp) * dt
            elif d < 190:
                e.x -= (ux * e.sp) * dt
                e.y -= (uy * e.sp) * dt
            if e.burst > 0:
                e.bt = (e.bt or 0) - dt
                if e.bt <= 0:
                    e.bt = 0.13
                    e.burst -= 1
                    S.es.push({"x": e.x, "y": e.y, "vx": ux * 360, "vy": uy * 360, "dmg": 6, "life": 2})
            elif (e.t <= 0) and (d < 560):
                e.t = rnd(2, 2.8)
                e.burst = 3
                e.bt = 0
        elif e.type == "bruiser":
            e.x += (ux * e.sp) * dt
            e.y += (uy * e.sp) * dt
            if (d < (e.r + 16)) and (e.cd <= 0):
                e.cd = 0.9
                hurt(g, 16)
        else:
            if d > 230:
                e.x += (ux * e.sp) * dt
                e.y += (uy * e.sp) * dt
            e.rt -= dt
            if e.rt <= 0:
                e.rt = 4.2
                S.ring.push({"x": e.x, "y": e.y, "r": 30, "max": 420, "hit": False})
                g.tone(300, 0.3, "sawtooth", 0.06)
            if e.t <= 0:
                e.t = 8
                S.q.push("kid", "kid")
                S.qt = 0.2
            if (d < (e.r + 16)) and (e.cd <= 0):
                e.cd = 0.9
                hurt(g, 20)
        e.sp = sp0
    S.en.forEach(_cbalda_19)
    S.en = S.en.filter(lambda e: not e.dead)
    cfor let i = S.es.length - 1; i >= 0; i -= 1:
        const s = S.es[i]
        s.x += s.vx * dt
        s.y += s.vy * dt
        s.life -= dt
        if ((((s.life <= 0) or (s.x < 0)) or (s.x > W)) or (s.y < 0)) or (s.y > H):
            S.es.splice(i, 1)
            continue
        if Math.hypot(s.x - p.x, s.y - p.y) < 19:
            hurt(g, s.dmg)
            S.es.splice(i, 1)
    cfor let i = S.bal.length - 1; i >= 0; i -= 1:
        const b = S.bal[i]
        b.t += dt
        if b.t >= b.dur:
            if Math.hypot(p.x - b.tx, p.y - b.ty) < (b.r + 8):
                hurt(g, b.dmg)
            g.burst(b.tx, b.ty, 14, ["#fb923c", "#fff", "#22d3ee"], 260)
            S.bal.splice(i, 1)
    cfor let i = S.ring.length - 1; i >= 0; i -= 1:
        const r = S.ring[i]
        r.r += 260 * dt
        if (not r.hit) and (Math.abs(Math.hypot(p.x - r.x, p.y - r.y) - r.r) < 14):
            r.hit = True
            hurt(g, 18)
        if r.r > r.max:
            S.ring.splice(i, 1)
    if ((S.state == "fight") and (not S.q.length)) and (not S.en.length):
        S.state = "clear"
        const bonus = 10 * S.wave
        coins(g, bonus)
        p.hp = Math.min(p.max, p.hp + 30)
        S.bt = "Wave cleared! +" + bonus
        S.ban = 3
        g.tone(880, 0.3, "sine", 0.08)
        g.burst(W / 2, H / 2, 30, ["#22d3ee", "#f97316", "#fff"], 380)
        save(S)
    if S.state == "clear":
        if p.x < 44:
            toHub(g)
        elif p.x > (W - 44):
            startWave(g, S.wave + 1)
def drawFloor(g, hub):
    c = g.c
    c.fillStyle = "#f4fcfe" if hub else "#eef9fc"
    c.fillRect(0, 0, W, H)
    cfor let x = 0; x < W; x += 60:
        cfor let y = 70; y < H; y += 60:
            if ((x + y) / 60) % 2:
                c.fillStyle = "rgba(6,182,212,.06)"
                c.fillRect(x, y, 60, 60)
    c.fillStyle = "rgba(6,182,212,.13)"
    cfor let x = 20; x < W; x += 34:
        c.beginPath()
        c.arc(x, 40, 2, 0, 7)
        c.fill()
def person(c, x, y, col, face, r, step):
    r = r or 16
    bob = Math.sin(step or 0) * 2
    c.fillStyle = "rgba(8,80,110,.22)"
    c.beginPath()
    c.ellipse(x + 3, y + (r * 0.55), r, r * 0.72, 0, 0, 7)
    c.fill()
    c.fillStyle = "#f97316"
    c.beginPath()
    c.ellipse(x - (r * 0.45), (y + (r * 0.6)) + bob, r * 0.32, r * 0.4, 0, 0, 7)
    c.ellipse(x + (r * 0.45), (y + (r * 0.6)) - bob, r * 0.32, r * 0.4, 0, 0, 7)
    c.fill()
    c.fillStyle = col
    c.beginPath()
    c.arc(x, y, r, 0, 7)
    c.fill()
    c.fillStyle = "rgba(255,255,255,.5)"
    c.beginPath()
    c.ellipse(x - (r * 0.3), y - (r * 0.4), r * 0.4, r * 0.22, -0.5, 0, 7)
    c.fill()
    c.fillStyle = "#0c2f3f"
    c.beginPath()
    c.arc((x - (r * 0.3)) + (face * 2), y, r * 0.15, 0, 7)
    c.arc((x + (r * 0.3)) + (face * 2), y, r * 0.15, 0, 7)
    c.fill()
# every weapon has its own shape: this draws it facing right, from the hand (0, 0) forward
def modelGun(c, k, t, kick, g):
    c.save()
    c.translate((-kick) * 5, 0)
    c.lineCap = "round"
    c.lineJoin = "round"
    @arrow
    def _cbalda_20(x, y, w, h, r, col):
        c.fillStyle = col
        g.rr(x, y, w, h, r)
        c.fill()
    R = _cbalda_20
    dark = "#0c2f3f"
    switch k:
        case "pistol":
            R(8, -5, 20, 9, 3, "#22d3ee")
            R(10, 3, 7, 10, 2, "#0e7490")
            R(28, -3, 8, 6, 2, dark)
            c.strokeStyle = dark
            c.lineWidth = 2
            c.beginPath()
            c.arc(21, 5, 4, 0.2, 2.9)
            c.stroke()
            break
        case "rifle":
            R(-4, -4, 12, 8, 2, "#0e7490")
            R(6, -5, 20, 10, 3, "#0891b2")
            R(24, -3, 24, 6, 2, "#155e75")
            R(46, -4, 5, 8, 2, dark)
            R(14, -10, 13, 5, 2, "#334155")
            c.fillStyle = "#67e8f9"
            c.beginPath()
            c.arc(26, -7.500, 2.200, 0, 7)
            c.fill()
            R(10, 4, 14, 6, 3, "#67e8f9")
            break
        case "shotgun":
            R(-2, -4, 14, 8, 2, "#7c2d12")
            R(10, -8, 36, 6, 3, "#f97316")
            R(10, 2, 36, 6, 3, "#ea580c")
            R(22, -5, 11, 10, 3, dark)
            c.strokeStyle = "#fff"
            c.lineWidth = 1.800
            c.beginPath()
            c.moveTo(44, -8)
            c.lineTo(44, 8)
            c.stroke()
            break
        case "bubble":
            R(-2, -2, 32, 4, 2, "#f9a8d4")
            c.strokeStyle = "#a5f3fc"
            c.lineWidth = 3.500
            c.fillStyle = "rgba(186,230,253,.4)"
            c.beginPath()
            c.arc(38, 0, 10, 0, 7)
            c.fill()
            c.stroke()
            c.strokeStyle = "rgba(244,114,182,.7)"
            c.lineWidth = 1.600
            c.beginPath()
            c.arc(38, 0, 6.500, 0.4, 1.900)
            c.stroke()
            c.strokeStyle = "#fff"
            c.lineWidth = 1.800
            for x, y, r in [[53, -8, 3.500], [50, 8, 2.500], [58, 1, 2]]:
                c.beginPath()
                c.arc(x + (Math.sin((t * 3) + x) * 1.500), y, r, 0, 7)
                c.stroke()
            break
        case "whirl":
            R(2, -7, 26, 14, 6, "#6366f1")
            R(10, -10, 9, 5, 2, "#a5b4fc")
            c.fillStyle = "#c7d2fe"
            c.beginPath()
            c.moveTo(24, -6)
            c.lineTo(40, -12)
            c.lineTo(40, 12)
            c.lineTo(24, 6)
            c.closePath()
            c.fill()
            c.strokeStyle = "#4f46e5"
            c.lineWidth = 2.500
            c.save()
            c.translate(32, 0)
            c.rotate(t * 4)
            cfor let a = 0; a < 2; a += 1:
                c.beginPath()
                cfor let u = 0; u <= 1; u += 0.12:
                    const an = (a * 3.1416) + (u * 3.4)
                    const rr = 1 + (u * 8)
                    c.lineTo(Math.cos(an) * rr, Math.sin(an) * rr) if u else c.moveTo(Math.cos(an) * rr, Math.sin(an) * rr)
                c.stroke()
            c.restore()
            break
        case "hose":
            c.strokeStyle = "#0284c7"
            c.lineWidth = 6
            c.beginPath()
            c.moveTo(8, 0)
            c.bezierCurveTo(-6, 14, -20, -12, -28, 6)
            c.stroke()
            c.strokeStyle = "#7dd3fc"
            c.lineWidth = 6
            c.beginPath()
            c.arc(2, 0, 8, 0, 7)
            c.stroke()
            R(12, -4.500, 28, 9, 3, "#38bdf8")
            c.strokeStyle = dark
            c.lineWidth = 2
            for x in [18, 24, 30]:
                c.beginPath()
                c.moveTo(x, -4.500)
                c.lineTo(x, 4.500)
                c.stroke()
            R(40, -3, 5, 6, 2, dark)
            break
        case "boom":
            c.strokeStyle = "#facc15"
            c.lineWidth = 7.500
            c.beginPath()
            c.moveTo(20, -14)
            c.lineTo(34, 0)
            c.lineTo(20, 14)
            c.stroke()
            c.strokeStyle = "#fff"
            c.lineWidth = 2.200
            c.setLineDash([4, 7])
            c.stroke()
            c.setLineDash([])
            R(2, -2, 14, 4, 2, "#92400e")
            break
        case "jelly":
            R(6, -6, 34, 12, 6, "#f472b6")
            c.fillStyle = "#fbcfe8"
            c.beginPath()
            c.arc(22, -6, 10, Math.PI, 0)
            c.fill()
            c.strokeStyle = "#f9a8d4"
            c.lineWidth = 2.500
            for x in [14, 22, 30]:
                c.beginPath()
                c.moveTo(x, -6)
                c.quadraticCurveTo(x + (Math.sin((t * 5) + x) * 3), 2, x, 9)
                c.stroke()
            c.fillStyle = dark
            c.beginPath()
            c.arc(40, 0, 4.500, 0, 7)
            c.fill()
            break
        case "launcher":
            R(6, -6, 28, 12, 4, "#fb923c")
            R(14, -6, 5, 12, 0, "#ea580c")
            c.fillStyle = "#f97316"
            c.beginPath()
            c.ellipse(41, 0, 9, 11, 0, 0, 7)
            c.fill()
            c.fillStyle = "rgba(255,255,255,.6)"
            c.beginPath()
            c.ellipse(38, -4, 2.500, 3.500, 0, 0, 7)
            c.fill()
            c.fillStyle = "#c2410c"
            c.beginPath()
            c.moveTo(33, 0)
            c.lineTo(28, -3)
            c.lineTo(28, 3)
            c.fill()
            break
        case "mine":
            c.strokeStyle = "#334155"
            c.lineWidth = 3
            c.beginPath()
            c.moveTo(2, 0)
            c.lineTo(16, 0)
            c.stroke()
            c.strokeStyle = "#0e7490"
            c.lineWidth = 3.500
            cfor let a = 0; a < 8; a += 1:
                const an = a * 0.785
                c.beginPath()
                c.moveTo(26 + (Math.cos(an) * 10), Math.sin(an) * 10)
                c.lineTo(26 + (Math.cos(an) * 16), Math.sin(an) * 16)
                c.stroke()
            c.fillStyle = "#155e75"
            c.beginPath()
            c.arc(26, 0, 11, 0, 7)
            c.fill()
            c.fillStyle = "#f97316" if (Math.floor(t * 4) % 2) else "#fde68a"
            c.beginPath()
            c.arc(26, 0, 4, 0, 7)
            c.fill()
            break
        case "turret":
            R(2, -2.500, 18, 5, 2, "#334155")
            c.save()
            c.translate(30, 0)
            c.rotate(t * 3)
            c.strokeStyle = "#34d399"
            c.lineWidth = 5
            cfor let a = 0; a < 2; a += 1:
                c.beginPath()
                c.moveTo(0, 0)
                c.lineTo(Math.cos(a * Math.PI) * 13, Math.sin(a * Math.PI) * 13)
                c.stroke()
            c.fillStyle = "#d1fae5"
            c.beginPath()
            c.arc(13, 0, 2.500, 0, 7)
            c.arc(-13, 0, 2.500, 0, 7)
            c.fill()
            c.restore()
            c.fillStyle = "#059669"
            c.beginPath()
            c.arc(30, 0, 8, 0, 7)
            c.fill()
            c.fillStyle = "#ecfdf5"
            c.beginPath()
            c.arc(30, 0, 3, 0, 7)
            c.fill()
            break
        case "tidal":
            R(0, -6, 12, 12, 3, "#0369a1")
            c.fillStyle = "#38bdf8"
            c.beginPath()
            c.moveTo(10, -5)
            c.lineTo(38, -15)
            c.lineTo(38, 15)
            c.lineTo(10, 5)
            c.closePath()
            c.fill()
            c.strokeStyle = "#fff"
            c.lineWidth = 2.500
            for off in [14, 24]:
                c.beginPath()
                c.arc(off - 8, 0, 4 + (off * 0.22), -0.9, 0.9)
                c.stroke()
            break
        case "balloon":
            R(-2, -2, 16, 4, 2, "#f9a8d4")
            c.fillStyle = "#60a5fa"
            c.beginPath()
            c.ellipse(26, 0, 13, 11, 0, 0, 7)
            c.fill()
            c.fillStyle = "rgba(255,255,255,.6)"
            c.beginPath()
            c.ellipse(22, -4, 4, 3, -0.5, 0, 7)
            c.fill()
            c.fillStyle = "#2563eb"
            c.beginPath()
            c.moveTo(13, 0)
            c.lineTo(9, -3)
            c.lineTo(9, 3)
            c.closePath()
            c.fill()
            break
        default:
            R(8, -5, 28, 10, 4, "#22d3ee")
    c.restore()
def drawPlayer(g):
    c = g.c
    S = g.S
    p = S.p
    G = gun(S.sv, S.sv.gun)
    N = noodle(S.sv)
    a = p.sa
    if (p.inv > 0) and (Math.floor(g.t * 16) % 2):
        return
    m = g.mouse
    aim = Math.atan2(m.y - p.y, m.x - p.x) if m else 0
    person(c, p.x, p.y, "#0891b2", p.face, 16, p.step)
    c.save()
    c.translate(p.x, p.y)
    c.rotate(aim)
    if Math.cos(aim) < 0:
        c.scale(1, -1)
    modelGun(c, S.sv.gun, g.t, p.kick or 0, g)
    c.restore()
    if p.swing > 0:
        const sd = p.sdur or 0.2
        const k = 1 - (p.swing / sd)
        const half = Math.min(N.arc, 6.2) / 2
        const ang = (a - half) + ((k * half) * 2)
        c.save()
        c.translate(p.x, p.y)
        c.rotate(ang)
        meleeSprite(c, N.k, N.reach, N.lv)
        c.restore()
        c.strokeStyle = ("rgba(255,255,255," + ((0.6 * p.swing) / sd)) + ")"
        c.lineWidth = 8
        c.beginPath()
        c.arc(p.x, p.y, N.reach * 0.9, a - half, ang)
        c.stroke()
    else:
        c.save()
        c.translate(p.x, p.y)
        c.rotate(aim + 2.4)
        meleeSprite(c, N.k, Math.min(N.reach, 50), N.lv)
        c.restore()
def drawEnemy(g, e):
    c = g.c
    person(c, e.x, e.y, "#ffffff" if (e.flash > 0) else ("#93c5fd" if (e.chill > 0) else e.col), 1 if (e.x < g.S.p.x) else (-1), e.r, (g.t * 6) + e.x)
    d = Math.atan2(g.S.p.y - e.y, g.S.p.x - e.x)
    if e.type == "soaker":
        c.save()
        c.translate(e.x, e.y)
        c.rotate(d)
        c.fillStyle = "#0891b2"
        g.rr(8, -4, 24, 9, 4)
        c.fill()
        c.restore()
    if e.type == "bruiser":
        c.fillStyle = "#fff"
        c.fillRect(e.x - (e.r * 0.7), e.y - 5, e.r * 1.4, 9)
        c.fillStyle = "#0c2f3f"
        c.beginPath()
        c.arc(e.x - 7, e.y - 1, 4, 0, 7)
        c.arc(e.x + 7, e.y - 1, 4, 0, 7)
        c.fill()
    if e.type == "captain":
        c.fillStyle = "#fff"
        g.rr(e.x - 24, (e.y - e.r) - 14, 48, 14, 7)
        c.fill()
        c.fillStyle = "#0891b2"
        c.fillRect(e.x - 24, (e.y - e.r) - 6, 48, 4)
    if e.type == "kid":
        c.fillStyle = "#f97316"
        c.beginPath()
        c.arc(e.x + (Math.cos(d) * 16), e.y + (Math.sin(d) * 16), 6, 0, 7)
        c.fill()
    if e.chill > 0:
        c.strokeStyle = "rgba(186,230,253,.95)"
        c.lineWidth = 4
        c.beginPath()
        c.arc(e.x, e.y, e.r + 3, 0, 7)
        c.stroke()
    w = e.r * 2
    c.fillStyle = "rgba(15,23,42,.18)"
    g.rr(e.x - (w / 2), (e.y - e.r) - 12, w, 6, 3)
    c.fill()
    c.fillStyle = "#f97316" if (e.type == "captain") else "#22d3ee"
    g.rr(e.x - (w / 2), (e.y - e.r) - 12, Math.max(3, w * clamp(e.hp / e.max, 0, 1)), 6, 3)
    c.fill()
def hud(g):
    c = g.c
    S = g.S
    p = S.p
    G = gun(S.sv, S.sv.gun)
    N = noodle(S.sv)
    c.fillStyle = "rgba(15,23,42,.12)"
    g.rr(110, 24, 200, 14, 7)
    c.fill()
    c.fillStyle = "#f97316" if (p.hp < 35) else "#22d3ee"
    g.rr(110, 24, Math.max(8, 200 * clamp(p.hp / p.max, 0, 1)), 14, 7)
    c.fill()
    c.fillStyle = "#0c2f3f"
    c.font = g.font(700, 12)
    c.textAlign = "left"
    c.fillText("HEALTH", 110, 56)
    c.fillStyle = "rgba(15,23,42,.12)"
    g.rr(110, 62, 200, 10, 5)
    c.fill()
    c.fillStyle = G.col
    g.rr(110, 62, Math.max(6, 200 * clamp(p.tank / G.tank, 0, 1)), 10, 5)
    c.fill()
    c.fillStyle = "#0c2f3f"
    c.fillText((((((G.name.toUpperCase() + " (Lv ") + G.lv) + ")  ·  ") + MELEE[N.k].name.toUpperCase()) + " Lv ") + N.lv, 110, 90)
    if S.scene == "arena":
        const it = S.sv.items
        c.textAlign = "left"
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 13)
        c.fillText((((("Z lemonade " + (it.lemonade or 0)) + "    X ice pop ") + (it.icepop or 0)) + "    C sports drink ") + (it.drink or 0), 24, H - 16)
        if (S.buff.dmg > 0) or (S.buff.speed > 0):
            c.fillStyle = "#f97316"
            c.fillText(((("POWER " + Math.ceil(S.buff.dmg)) + "s  ") if (S.buff.dmg > 0) else "") + ((("SPEED " + Math.ceil(S.buff.speed)) + "s") if (S.buff.speed > 0) else ""), 24, H - 34)
    c.textAlign = "right"
    c.fillStyle = "#0891b2"
    c.font = g.font(700, 14)
    c.fillText("WAVE" if (S.scene == "arena") else "COINS", W - 24, 36)
    c.fillStyle = "#0c2f3f"
    c.font = g.font(700, 30)
    c.fillText(S.wave if (S.scene == "arena") else S.sv.coins, W - 24, 68)
    if S.scene == "arena":
        c.fillStyle = "#f97316"
        c.font = g.font(700, 16)
        c.fillText("Coins " + S.sv.coins, W - 24, 90)
def banner(g, text, sub):
    c = g.c
    c.globalAlpha = clamp(g.S.ban, 0, 1)
    c.textAlign = "center"
    c.font = g.font(700, 46)
    c.fillStyle = "#fff"
    c.strokeStyle = "#f97316"
    c.lineWidth = 9
    c.lineJoin = "round"
    c.strokeText(text, W / 2, 210)
    c.fillText(text, W / 2, 210)
    if sub:
        c.font = g.font(700, 18)
        c.fillStyle = "#0c2f3f"
        c.lineWidth = 0
        c.fillText(sub, W / 2, 244)
    c.globalAlpha = 1
def drawHub(g):
    c = g.c
    S = g.S
    t = g.t
    drawFloor(g, True)
    # the decorative pool, umbrellas and the shop booth
    pw = c.createLinearGradient(0, 400, 0, 520)
    pw.addColorStop(0, "#4be0f4")
    pw.addColorStop(1, "#0fb4d4")
    c.fillStyle = pw
    g.rr(30, 390, 300, 120, 24)
    c.fill()
    cfor let x = 40; x < 320; x += 12:
        c.fillStyle = "#fff" if (Math.floor(x / 12) % 3) else "#f97316"
        c.beginPath()
        c.arc(x, 392, 3.4, 0, 7)
        c.fill()
    js(r"""[[640, 400], [780, 430]].forEach(([x, y]) => { c.fillStyle = 'rgba(8,80,110,.18)'; c.beginPath(); c.ellipse(x + 6, y + 10, 50, 40, 0, 0, 7); c.fill(); for (let k = 0; k < 8; k++) { c.fillStyle = k % 2 ? '#fff' : '#f97316'; c.beginPath(); c.moveTo(x, y); c.arc(x, y, 46, k * Math.PI / 4, (k + 1) * Math.PI / 4); c.closePath(); c.fill(); } c.fillStyle = '#0891b2'; c.beginPath(); c.arc(x, y, 5, 0, 7); c.fill(); });""")
    @arrow
    def _cbalda_21(b):
        cx = b.x + (b.w / 2)
        sw = b.w / 8
        c.fillStyle = "rgba(8,80,110,.2)"
        g.rr(b.x + 4, b.y + 8, b.w, b.h, 14)
        c.fill()
        c.fillStyle = "#fff"
        g.rr(b.x, b.y, b.w, b.h, 14)
        c.fill()
        cfor let k = 0; k < 8; k += 1:
            c.fillStyle = "#fff" if (k % 2) else b.col
            c.fillRect(b.x + (k * sw), b.y - 4, sw, 28)
        c.fillStyle = "#22d3ee" if (b.id == "guns") else ("#fde68a" if (b.id == "snack") else "#c4b5fd")
        c.fillRect(b.x, b.y + 50, b.w, 24)
        c.fillStyle = "#0c2f3f"
        c.font = g.font(700, 17 if (b.w > 195) else 15)
        c.textAlign = "center"
        c.fillText(b.name, cx, b.y + 44)
        person(c, cx, b.y - 22, b.col, 1, 16, 0)
        c.fillStyle = "#fff"
        g.rr(cx - 17, b.y - 42, 34, 10, 5)
        c.fill()
        if b.id == "snack":
            c.fillStyle = "#fde047"
            g.rr(b.x + 14, b.y + 56, 12, 14, 3)
            c.fill()
            c.fillStyle = "#f43f5e"
            c.beginPath()
            c.arc(b.x + 44, b.y + 62, 6, 0, 7)
            c.fill()
            c.fillStyle = "#22d3ee"
            g.rr(b.x + 62, b.y + 54, 9, 18, 3)
            c.fill()
        if b.id == "locker":
            c.fillStyle = "#7c3aed"
            cfor let k = 0; k < 3; k += 1:
                g.rr((b.x + 12) + (k * 24), b.y + 54, 18, 18, 3)
                c.fill()
            c.fillStyle = "#fff"
            c.fillRect(b.x + 18, b.y + 60, 6, 2)
    BOOTHS.forEach(_cbalda_21)
    # the resting room door
    c.fillStyle = "rgba(8,80,110,.2)"
    g.rr(REST.x + 5, REST.y + 8, REST.w, REST.h, 16)
    c.fill()
    c.fillStyle = "#7c3aed"
    g.rr(REST.x, REST.y, REST.w, REST.h, 16)
    c.fill()
    c.fillStyle = "#0b1020"
    g.rr(REST.x + 62, REST.y + 36, 66, 54, 10)
    c.fill()
    c.fillStyle = "#fde047"
    c.font = g.font(700, 15)
    c.textAlign = "center"
    c.fillText("RESTING ROOM", REST.x + 95, REST.y + 26)
    hu = Math.floor(t * 2) % 2
    c.fillStyle = "#22d3ee" if hu else "#f472b6"
    c.fillRect(REST.x + 72, REST.y + 46, 6, 6)
    c.fillRect(REST.x + 88, REST.y + 52, 6, 6)
    c.fillRect(REST.x + 104, REST.y + 46, 6, 6)
    # the dive pool: a sign, a ladder, and coins glinting under the water
    c.fillStyle = "rgba(8,80,110,.2)"
    g.rr(POOL.x + 50, POOL.y - 40, 200, 30, 10)
    c.fill()
    c.fillStyle = "#fff"
    g.rr(POOL.x + 46, POOL.y - 44, 200, 30, 10)
    c.fill()
    c.fillStyle = "#0c2f3f"
    c.font = g.font(700, 15)
    c.textAlign = "center"
    c.fillText("DIVE POOL", POOL.x + 146, POOL.y - 24)
    c.strokeStyle = "#cbd5e1"
    c.lineWidth = 5
    c.lineCap = "round"
    c.beginPath()
    c.moveTo(POOL.x + 286, POOL.y + 10)
    c.lineTo(POOL.x + 286, POOL.y + 60)
    c.moveTo(POOL.x + 270, POOL.y + 10)
    c.lineTo(POOL.x + 270, POOL.y + 60)
    cfor let k = 0; k < 3; k += 1:
        c.moveTo(POOL.x + 270, (POOL.y + 20) + (k * 14))
        c.lineTo(POOL.x + 286, (POOL.y + 20) + (k * 14))
    c.stroke()
    cfor let k = 0; k < 5; k += 1:
        const gx = ((POOL.x + 40) + (k * 52)) + (Math.sin((t * 1.3) + k) * 4)
        const gy = (POOL.y + 60) + ((k * 37) % 40)
        c.globalAlpha = 0.15 if (S.diveCd > 0) else (0.55 + (0.4 * Math.sin((t * 3) + k)))
        c.fillStyle = "#fde047"
        c.beginPath()
        c.arc(gx, gy, 6, 0, 7)
        c.fill()
        c.globalAlpha = 1
    if poolSpot(S) and (S.diveCd <= 0):
        c.strokeStyle = "rgba(249,115,22,.6)"
        c.lineWidth = 4
        c.setLineDash([10, 8])
        g.rr(POOL.x - 6, POOL.y - 6, POOL.w + 12, POOL.h + 12, 28)
        c.stroke()
        c.setLineDash([])
    # gate to the arena
    cfor let y = 210; y < 330; y += 24:
        c.fillStyle = "#fff" if ((y / 24) % 2) else "#f97316"
        c.fillRect(W - 40, y, 40, 24)
    c.fillStyle = "#0c2f3f"
    c.font = g.font(700, 14)
    c.textAlign = "center"
    c.save()
    c.translate(W - 52, 270)
    c.rotate((-Math.PI) / 2)
    c.fillText("FIGHT  >", 0, 0)
    c.restore()
    # the training floaty
    d = S.dummy
    sh = (Math.sin(t * 60) * 3) if (d.hit > 0) else 0
    c.fillStyle = "rgba(8,80,110,.2)"
    c.beginPath()
    c.ellipse(d.x + 5, d.y + 12, 34, 24, 0, 0, 7)
    c.fill()
    c.save()
    c.translate(d.x + sh, d.y)
    cfor let k = 0; k < 8; k += 1:
        c.fillStyle = "#fff" if (k % 2) else "#f97316"
        c.beginPath()
        c.moveTo(0, 0)
        c.arc(0, 0, 30, (k * Math.PI) / 4, ((k + 1) * Math.PI) / 4)
        c.closePath()
        c.fill()
    c.fillStyle = "#18c5e2"
    c.beginPath()
    c.arc(0, 0, 13, 0, 7)
    c.fill()
    c.restore()
    c.fillStyle = "#64748b"
    c.font = "600 12px Inter, system-ui, sans-serif"
    c.textAlign = "center"
    c.fillText("training floaty", d.x, d.y + 50)
    drawGadgets(g)
    S.ps.forEach(lambda s: drawShot(g, s))
    drawPlayer(g)
    hud(g)
    c.textAlign = "center"
    c.fillStyle = "#0c2f3f"
    c.font = g.font(700, 16)
    if S.hint:
        c.fillStyle = "#f97316"
        g.rr((W / 2) - 130, 486, 260, 34, 17)
        c.fill()
        c.fillStyle = "#fff"
        c.fillText(S.hint, W / 2, 509)
    else:
        c.fillStyle = "#64748b"
        c.font = "600 13px Inter, system-ui, sans-serif"
        c.fillText("Click shoots  ·  Space or right click swings your melee weapon, V switches it  ·  Q switches gun  ·  E at a shop or the dive pool", W / 2, 526)
def drawGadgets(g):
    c = g.c
    S = g.S
    t = g.t
    @arrow
    def _cbalda_22(q):
        a = Math.min(1, q.t / 1.2)
        c.save()
        c.globalAlpha = 0.55 * a
        c.fillStyle = "#60a5fa"
        c.beginPath()
        c.ellipse(q.x, q.y, q.r, q.r * 0.62, 0, 0, TAU)
        c.fill()
        c.globalAlpha = 0.9 * a
        c.strokeStyle = "#e0f2fe"
        c.lineWidth = 3
        c.setLineDash([8, 10])
        c.lineDashOffset = (-t) * 20
        c.beginPath()
        c.ellipse(q.x, q.y, q.r * 0.8, q.r * 0.5, 0, 0, TAU)
        c.stroke()
        c.restore()
    (S.pud or []).forEach(_cbalda_22)
    @arrow
    def _cbalda_23(m):
        armed = m.arm <= 0
        c.fillStyle = "rgba(8,80,110,.22)"
        c.beginPath()
        c.ellipse(m.x + 3, m.y + 6, 15, 10, 0, 0, 7)
        c.fill()
        c.strokeStyle = "#0e7490"
        c.lineWidth = 3
        cfor let k = 0; k < 8; k += 1:
            const a = k * 0.785
            c.beginPath()
            c.moveTo(m.x + (Math.cos(a) * 12), m.y + (Math.sin(a) * 12))
            c.lineTo(m.x + (Math.cos(a) * 18), m.y + (Math.sin(a) * 18))
            c.stroke()
        c.fillStyle = "#155e75"
        c.beginPath()
        c.arc(m.x, m.y, 13, 0, 7)
        c.fill()
        c.fillStyle = "#f97316" if (armed and (Math.floor(t * 4) % 2)) else "#fde68a"
        c.beginPath()
        c.arc(m.x, m.y, 5, 0, 7)
        c.fill()
        if armed:
            c.strokeStyle = "rgba(249,115,22,.35)"
            c.lineWidth = 2
            c.setLineDash([5, 6])
            c.beginPath()
            c.arc(m.x, m.y, 46, 0, 7)
            c.stroke()
            c.setLineDash([])
    S.mines.forEach(_cbalda_23)
    @arrow
    def _cbalda_24(w):
        k = Math.min(1, w.t / 0.6)
        r0 = 150
        c.save()
        c.translate(w.x, w.y)
        c.globalAlpha = k
        c.fillStyle = "rgba(129,140,248,.16)"
        c.beginPath()
        c.arc(0, 0, r0, 0, 7)
        c.fill()
        c.strokeStyle = "rgba(129,140,248,.85)"
        c.lineWidth = 5
        c.lineCap = "round"
        c.rotate(t * 3.5)
        cfor let a = 0; a < 3; a += 1:
            c.beginPath()
            cfor let u = 0; u <= 1; u += 0.05:
                const ang = (a * 2.094) + (u * 4.2)
                const rr = 12 + (u * (r0 - 14))
                c.lineTo(Math.cos(ang) * rr, Math.sin(ang) * rr) if u else c.moveTo(Math.cos(ang) * rr, Math.sin(ang) * rr)
            c.stroke()
        c.strokeStyle = "rgba(255,255,255,.85)"
        c.lineWidth = 3
        c.setLineDash([6, 12])
        c.beginPath()
        c.arc(0, 0, r0 * 0.55, 0, 7)
        c.stroke()
        c.setLineDash([])
        c.fillStyle = "#312e81"
        c.beginPath()
        c.arc(0, 0, 9, 0, 7)
        c.fill()
        c.restore()
    S.whirls.forEach(_cbalda_24)
    @arrow
    def _cbalda_25(q):
        c.fillStyle = "rgba(8,80,110,.22)"
        c.beginPath()
        c.ellipse(q.x + 3, q.y + 7, 20, 13, 0, 0, 7)
        c.fill()
        c.strokeStyle = "#34d399"
        c.lineWidth = 7
        c.lineCap = "round"
        cfor let k = 0; k < 2; k += 1:
            const b = q.a + (k * Math.PI)
            c.beginPath()
            c.moveTo(q.x, q.y)
            c.lineTo(q.x + (Math.cos(b) * 18), q.y + (Math.sin(b) * 18))
            c.stroke()
        c.fillStyle = "#059669"
        c.beginPath()
        c.arc(q.x, q.y, 11, 0, 7)
        c.fill()
        c.fillStyle = "#ecfdf5"
        c.beginPath()
        c.arc(q.x, q.y, 4, 0, 7)
        c.fill()
        c.strokeStyle = "rgba(52,211,153,.5)"
        c.lineWidth = 4
        c.beginPath()
        c.arc(q.x, q.y, 22, (-Math.PI) / 2, ((-Math.PI) / 2) + ((Math.PI * 2) * Math.max(0, q.t / 9)))
        c.stroke()
    S.tur.forEach(_cbalda_25)
def drawShot(g, s):
    c = g.c
    t = g.t
    if s.kind == "bubble":
        c.fillStyle = "rgba(186,230,253,.35)"
        c.beginPath()
        c.arc(s.x, s.y, s.r, 0, 7)
        c.fill()
        c.strokeStyle = "rgba(255,255,255,.95)"
        c.lineWidth = 2.5
        c.beginPath()
        c.arc(s.x, s.y, s.r, 0, 7)
        c.stroke()
        c.fillStyle = "rgba(255,255,255,.9)"
        c.beginPath()
        c.ellipse(s.x - (s.r * 0.35), s.y - (s.r * 0.4), s.r * 0.25, s.r * 0.15, -0.6, 0, 7)
        c.fill()
        c.strokeStyle = "rgba(244,114,182,.5)"
        c.lineWidth = 1.5
        c.beginPath()
        c.arc(s.x, s.y, s.r - 3, 0.3, 1.7)
        c.stroke()
        return
    if s.kind == "whirl":
        c.save()
        c.translate(s.x, s.y)
        c.rotate(s.ph)
        c.strokeStyle = "#818cf8"
        c.lineWidth = 3.500
        c.lineCap = "round"
        cfor let a = 0; a < 2; a += 1:
            c.beginPath()
            cfor let u = 0; u <= 1; u += 0.1:
                const ang = (a * 3.1416) + (u * 3.6)
                const rr = 2 + (u * 10)
                c.lineTo(Math.cos(ang) * rr, Math.sin(ang) * rr) if u else c.moveTo(Math.cos(ang) * rr, Math.sin(ang) * rr)
            c.stroke()
        c.fillStyle = "#e0e7ff"
        c.beginPath()
        c.arc(0, 0, 2.600, 0, 7)
        c.fill()
        c.restore()
        return
    if s.kind == "boom":
        c.save()
        c.translate(s.x, s.y)
        c.rotate(s.rot)
        c.strokeStyle = "#facc15"
        c.lineWidth = 8
        c.lineCap = "round"
        c.lineJoin = "round"
        c.beginPath()
        c.moveTo(-14, -8)
        c.lineTo(0, 6)
        c.lineTo(14, -8)
        c.stroke()
        c.strokeStyle = "#fff"
        c.lineWidth = 2.5
        c.setLineDash([5, 8])
        c.stroke()
        c.setLineDash([])
        c.restore()
        return
    if s.kind == "jelly":
        const w = Math.sin(s.ph) * 2
        const a = Math.atan2(s.vy, s.vx)
        c.save()
        c.translate(s.x, s.y)
        c.rotate(a + (Math.PI / 2))
        c.strokeStyle = "#f9a8d4"
        c.lineWidth = 2.5
        c.lineCap = "round"
        cfor let k = -1; k <= 1; k += 1:
            c.beginPath()
            c.moveTo(k * 4, 3)
            c.quadraticCurveTo((k * 4) + w, 10, (k * 4) - w, 17)
            c.stroke()
        c.fillStyle = "#f472b6"
        c.beginPath()
        c.arc(0, 0, 9, Math.PI, 0)
        c.lineTo(9, 4)
        c.lineTo(-9, 4)
        c.closePath()
        c.fill()
        c.fillStyle = "rgba(255,255,255,.7)"
        c.beginPath()
        c.arc(-3, -3, 2.5, 0, 7)
        c.fill()
        c.restore()
        return
    if s.kind == "tidal":
        c.save()
        c.translate(s.x, s.y)
        c.rotate(s.a)
        c.strokeStyle = "rgba(56,189,248,.9)"
        c.lineWidth = 14
        c.lineCap = "round"
        c.beginPath()
        c.arc(-24, 0, s.w, -1.0, 1.0)
        c.stroke()
        c.strokeStyle = "#fff"
        c.lineWidth = 4
        c.beginPath()
        c.arc(-24, 0, s.w + 4, -0.95, 0.95)
        c.stroke()
        c.fillStyle = "rgba(255,255,255,.85)"
        cfor let k = -3; k <= 3; k += 1:
            c.beginPath()
            c.arc((s.w - 24) - 2, (k * 15) + (Math.sin((t * 9) + k) * 2), 4, 0, 7)
            c.fill()
        c.restore()
        return
    if s.lob:
        const k = s.t / s.dur
        c.fillStyle = "rgba(8,80,110,.2)"
        c.beginPath()
        c.ellipse(s.x, s.y + (Math.sin(k * Math.PI) * 90), 10, 6, 0, 0, 7)
        c.fill()
        c.fillStyle = "#fb923c"
        c.beginPath()
        c.ellipse(s.x, s.y, 11, 13, 0, 0, 7)
        c.fill()
        c.strokeStyle = "rgba(249,115,22,.4)"
        c.lineWidth = 2
        c.setLineDash([4, 6])
        c.beginPath()
        c.arc(s.tx, s.ty, s.splash, 0, 7)
        c.stroke()
        c.setLineDash([])
        return
    c.fillStyle = s.col
    c.beginPath()
    c.arc(s.x, s.y, 5, 0, 7)
    c.fill()
    c.fillStyle = "rgba(255,255,255,.7)"
    c.beginPath()
    c.arc(s.x - 1, s.y - 1, 1.8, 0, 7)
    c.fill()
def drawArena(g):
    c = g.c
    S = g.S
    t = g.t
    drawFloor(g, False)
    c.fillStyle = "rgba(6,182,212,.1)"
    g.rr(300, 190, 360, 220, 40)
    c.fill()
    c.strokeStyle = "rgba(6,182,212,.35)"
    c.lineWidth = 4
    c.setLineDash([10, 12])
    c.stroke()
    c.setLineDash([])
    @arrow
    def _cbalda_26(b):
        k = b.t / b.dur
        c.strokeStyle = ("rgba(249,115,22," + (0.35 + (k * 0.5))) + ")"
        c.lineWidth = 3
        c.beginPath()
        c.arc(b.tx, b.ty, b.r, 0, 7)
        c.stroke()
        c.fillStyle = ("rgba(249,115,22," + (k * 0.2)) + ")"
        c.beginPath()
        c.arc(b.tx, b.ty, b.r * k, 0, 7)
        c.fill()
        by = b.ty - ((1 - k) * 280)
        c.fillStyle = "#f97316"
        c.beginPath()
        c.ellipse(b.tx, by, 11, 13, 0, 0, 7)
        c.fill()
    S.bal.forEach(_cbalda_26)
    @arrow
    def _cbalda_27(r):
        c.strokeStyle = "rgba(249,115,22,.8)"
        c.lineWidth = 8
        c.beginPath()
        c.arc(r.x, r.y, r.r, 0, 7)
        c.stroke()
        c.strokeStyle = "rgba(255,255,255,.7)"
        c.lineWidth = 3
        c.beginPath()
        c.arc(r.x, r.y, r.r - 6, 0, 7)
        c.stroke()
    S.ring.forEach(_cbalda_27)
    S.en.slice().sort(lambda a, b: a.y - b.y).forEach(lambda e: drawEnemy(g, e))
    @arrow
    def _cbalda_28(s):
        c.fillStyle = "#fb923c"
        c.beginPath()
        c.arc(s.x, s.y, 6, 0, 7)
        c.fill()
    S.es.forEach(_cbalda_28)
    drawGadgets(g)
    S.ps.forEach(lambda s: drawShot(g, s))
    drawPlayer(g)
    if S.state == "clear":
        js(r"""[[0, '<  PLAZA'], [W - 44, 'NEXT  >']].forEach(([x, lab], i) => { c.fillStyle = i ? 'rgba(249,115,22,.85)' : 'rgba(34,211,238,.85)'; c.fillRect(x, 140, 44, 260); c.fillStyle = '#fff'; c.font = g.font(700, 14); c.textAlign = 'center'; c.save(); c.translate(x + 24, 270); c.rotate(-Math.PI / 2); c.fillText(lab, 0, 0); c.restore(); });""")
    hud(g)
    if S.ban > 0:
        banner(g, S.bt, "Walk to a door: the plaza (shop) or the next wave" if (S.state == "clear") else "")
def itemIcon(c, k, x, y):
    c.save()
    c.translate(x, y)
    c.lineCap = "round"
    c.lineJoin = "round"
    if k == "lemonade":
        c.fillStyle = "#fde047"
        c.beginPath()
        c.moveTo(-10, -12)
        c.lineTo(10, -12)
        c.lineTo(7, 12)
        c.lineTo(-7, 12)
        c.closePath()
        c.fill()
        c.strokeStyle = "#ca8a04"
        c.lineWidth = 2.500
        c.stroke()
        c.strokeStyle = "#f43f5e"
        c.lineWidth = 3
        c.beginPath()
        c.moveTo(4, -12)
        c.lineTo(9, -20)
        c.stroke()
        c.fillStyle = "#fff"
        c.beginPath()
        c.arc(-3, -2, 2.500, 0, 7)
        c.fill()
    elif k == "icepop":
        c.fillStyle = "#f43f5e"
        g2(c, -7, -16, 14, 24, 7)
        c.fill()
        c.fillStyle = "#fda4af"
        g2(c, -4, -13, 4, 12, 2)
        c.fill()
        c.fillStyle = "#d6a15f"
        c.fillRect(-2, 8, 4, 10)
    elif k == "drink":
        c.fillStyle = "#22d3ee"
        g2(c, -7, -8, 14, 22, 5)
        c.fill()
        c.fillStyle = "#0c2f3f"
        c.fillRect(-4, -14, 8, 6)
        c.fillStyle = "#fff"
        c.fillRect(-7, 0, 14, 6)
        c.fillStyle = "#f97316"
        c.beginPath()
        c.moveTo(-2, 1)
        c.lineTo(3, 3)
        c.lineTo(-2, 5)
        c.fill()
    elif k == "hp":
        c.fillStyle = "#f97316"
        g2(c, -13, -12, 26, 24, 8)
        c.fill()
        c.fillStyle = "#fff"
        c.fillRect(-13, -2, 26, 5)
        c.fillStyle = "#0c2f3f"
        c.fillRect(-2, -12, 4, 24)
    elif k == "fins":
        c.fillStyle = "#22d3ee"
        c.beginPath()
        c.moveTo(-6, -14)
        c.lineTo(6, -14)
        c.lineTo(15, 14)
        c.lineTo(-15, 14)
        c.closePath()
        c.fill()
        c.strokeStyle = "#0e7490"
        c.lineWidth = 2.500
        for x in [-6, 0, 6]:
            c.beginPath()
            c.moveTo(x * 0.6, -6)
            c.lineTo(x * 1.5, 12)
            c.stroke()
    elif k == "tankup":
        c.fillStyle = "#38bdf8"
        g2(c, -9, -14, 18, 28, 7)
        c.fill()
        c.fillStyle = "rgba(255,255,255,.6)"
        c.fillRect(-5, -6, 10, 3)
        c.fillStyle = "#0c2f3f"
        c.fillRect(-4, -18, 8, 5)
    elif k == "goggles":
        c.strokeStyle = "#1e3a8a"
        c.lineWidth = 4
        c.beginPath()
        c.moveTo(-16, 0)
        c.lineTo(16, 0)
        c.stroke()
        c.fillStyle = "#93c5fd"
        for x in [-8, 8]:
            c.beginPath()
            c.arc(x, 0, 8, 0, 7)
            c.fill()
            c.strokeStyle = "#1e3a8a"
            c.lineWidth = 2.5
            c.stroke()
    elif k == "cap":
        c.fillStyle = "#a78bfa"
        c.beginPath()
        c.arc(0, 4, 14, Math.PI, 0)
        c.closePath()
        c.fill()
        c.strokeStyle = "#6d28d9"
        c.lineWidth = 2.5
        c.stroke()
        c.fillStyle = "#ede9fe"
        c.fillRect(-14, 3, 28, 4)
    elif k == "sunscreen":
        c.fillStyle = "#fbbf24"
        g2(c, -8, -10, 16, 26, 5)
        c.fill()
        c.fillStyle = "#fff"
        c.fillRect(-8, -2, 16, 7)
        c.fillStyle = "#f97316"
        c.fillRect(-4, -16, 8, 6)
        c.beginPath()
        c.arc(0, -22, 4, 0, 7)
        c.fill()
    elif k == "towel":
        c.fillStyle = "#fb7185"
        g2(c, -14, -10, 28, 22, 4)
        c.fill()
        c.fillStyle = "#fff"
        cfor let i = -9; i < 12; i += 8:
            c.fillRect(-14, i, 28, 4)
    elif k == "bottle":
        c.fillStyle = "#2dd4bf"
        g2(c, -8, -10, 16, 28, 6)
        c.fill()
        c.fillStyle = "#0c2f3f"
        c.fillRect(-5, -16, 10, 6)
        c.fillStyle = "rgba(255,255,255,.65)"
        c.fillRect(-4, -4, 4, 14)
    else:
        c.fillStyle = "#fbbf24"
        c.beginPath()
        c.arc(0, 0, 14, 0, 7)
        c.fill()
        c.strokeStyle = "#f59e0b"
        c.lineWidth = 3
        c.stroke()
        c.fillStyle = "#fef3c7"
        c.font = "700 16px sans-serif"
        c.textAlign = "center"
        c.fillText("$", 0, 6)
    c.restore()
def g2(c, x, y, w, h, r):
    r = Math.min(r, w / 2, h / 2)
    c.beginPath()
    c.moveTo(x + r, y)
    c.arcTo(x + w, y, x + w, y + h, r)
    c.arcTo(x + w, y + h, x, y + h, r)
    c.arcTo(x, y + h, x, y, r)
    c.arcTo(x, y, x + w, y, r)
    c.closePath()
# the Snack Bar sells things you use in a fight; the Lifeguard Locker sells gear that stays with you
def itemShop(g, S, px, py, pw, btn):
    c = g.c
    sv = S.sv
    snack = S.shopKind == "snack"
    all = Object.keys(ITEMS) if snack else Object.keys(GEAR)
    per = 4
    pages = Math.ceil(all.length / per)
    S.gpage = clamp(S.gpage or 0, 0, pages - 1)
    keys = all.slice(S.gpage * per, (S.gpage * per) + per)
    c.textAlign = "left"
    c.fillStyle = "#64748b"
    c.font = "500 14px Inter, system-ui, sans-serif"
    c.fillText("Things to use in a fight. You can carry up to 5 of each." if snack else "Gear you keep forever: every level is permanent.", px + 30, py + 90)
    @arrow
    def _cbalda_29(k, i):
        y = (py + 108) + (i * 72)
        c.fillStyle = "#f4fcfe"
        g.rr(px + 24, y, pw - 48, 66, 18)
        c.fill()
        c.fillStyle = "#e0f7fb"
        g.rr(px + 38, y + 9, 52, 52, 14)
        c.fill()
        itemIcon(c, k, px + 64, y + 33)
        if snack:
            const I = ITEMS[k]
            const have = sv.items[k] or 0
            c.fillStyle = "#0c2f3f"
            c.font = g.font(700, 18)
            c.textAlign = "left"
            c.fillText(I.name, px + 108, y + 30)
            c.fillStyle = "#64748b"
            c.font = "500 13.5px Inter, system-ui, sans-serif"
            c.fillText(I.desc, px + 108, y + 54)
            c.fillStyle = "#0891b2"
            c.font = "700 14px Inter, system-ui, sans-serif"
            c.fillText("You have " + have, px + 330, y + 30)
            @arrow
            def _cbalda_30():
                sv.coins -= I.price
                sv.items[k] = have + 1
                save(S)
                g.tone(820, 0.15, "sine", 0.07)
            btn((px + pw) - 200, y + 14, 160, 38, "Buy  " + I.price, _cbalda_30, (have < 5) and (sv.coins >= I.price))
        else:
            const G = GEAR[k]
            const lv = gearLv(sv, k)
            c.fillStyle = "#0c2f3f"
            c.font = g.font(700, 18)
            c.textAlign = "left"
            c.fillText(((G.name + "   Lv ") + lv) + " / 5", px + 108, y + 30)
            c.fillStyle = "#64748b"
            c.font = "500 13.5px Inter, system-ui, sans-serif"
            c.fillText(G.desc, px + 108, y + 54)
            cfor let q2 = 0; q2 < 5; q2 += 1:
                c.fillStyle = G.col if (q2 < lv) else "#e2e8f0"
                g.rr((px + 330) + (q2 * 24), y + 20, 20, 9, 4)
                c.fill()
            if lv < 5:
                const cost = G.costs[lv]
                @arrow
                def _cbalda_31():
                    sv.coins -= cost
                    sv.gear[k] = lv + 1
                    if k == "hp":
                        S.p.max += 20
                        S.p.hp += 20
                    save(S)
                    g.tone(880, 0.2, "sine", 0.07)
                    g.burst(px + 64, y + 35, 14, [G.col, "#fff"], 240)
                btn((px + pw) - 200, y + 14, 160, 38, "Upgrade  " + cost, _cbalda_31, sv.coins >= cost)
            else:
                c.fillStyle = "#f97316"
                c.font = g.font(700, 15)
                c.textAlign = "right"
                c.fillText("Max level!", (px + pw) - 44, y + 40)
    keys.forEach(_cbalda_29)
    if pages > 1:
        @arrow
        def _cbalda_32():
            S.gpage = Math.max(0, S.gpage - 1)
        btn(px + 30, py + 398, 110, 32, "< Back", _cbalda_32, S.gpage > 0, "#0891b2")
        @arrow
        def _cbalda_33():
            S.gpage = Math.min(pages - 1, S.gpage + 1)
        btn((px + pw) - 140, py + 398, 110, 32, "More >", _cbalda_33, S.gpage < (pages - 1), "#0891b2")
        c.textAlign = "center"
        c.fillStyle = "#64748b"
        c.font = "600 13px Inter, system-ui, sans-serif"
        c.fillText((("Page " + (S.gpage + 1)) + " of ") + pages, px + (pw / 2), py + 419)
def drawShop(g):
    c = g.c
    S = g.S
    sv = S.sv
    S.ui = []
    @arrow
    def _cbalda_34(x, y, w, h, label, fn, on, col):
        S.ui.push({"x": x, "y": y, "w": w, "h": h, "fn": None if (on == False) else fn})
        c.fillStyle = "#e2e8f0" if (on == False) else (col or "#f97316")
        g.rr(x, y, w, h, h / 2)
        c.fill()
        c.fillStyle = "#94a3b8" if (on == False) else "#fff"
        c.font = g.font(700, 15)
        c.textAlign = "center"
        c.fillText(label, x + (w / 2), (y + (h / 2)) + 5)
    btn = _cbalda_34
    c.fillStyle = "rgba(255,255,255,.72)"
    c.fillRect(0, 0, W, H)
    px = 100
    py = 50
    pw = 760
    ph = 440
    @arrow
    def _cbalda_35():
        pass
    S.ui.push({"x": px, "y": py, "w": pw, "h": ph, "fn": _cbalda_35})
    c.fillStyle = "#fff"
    g.rr(px, py, pw, ph, 28)
    c.fill()
    c.strokeStyle = "#d7f3f8"
    c.lineWidth = 3
    c.stroke()
    cfor let x = px + 28; x < ((px + pw) - 28); x += 42:
        c.fillStyle = "#22d3ee" if (Math.floor((x - px) / 42) % 2) else "#fb923c"
        c.fillRect(x, py, 24, 7)
    c.textAlign = "left"
    c.fillStyle = "#0c2f3f"
    c.font = g.font(700, 26)
    c.fillText(SHOPNAME[S.shopKind or "guns"], px + 30, py + 52)
    c.textAlign = "right"
    c.fillStyle = "#f97316"
    c.font = g.font(700, 24)
    c.fillText(sv.coins + " coins", (px + pw) - 70, py + 52)
    @arrow
    def _cbalda_36():
        S.shop = False
    btn((px + pw) - 54, py + 24, 34, 34, "X", _cbalda_36, True, "#94a3b8")
    if (S.shopKind == "snack") or (S.shopKind == "locker"):
        itemShop(g, S, px, py, pw, btn)
        return
    @arrow
    def _cbalda_38(n, i):
        @arrow
        def _cbalda_39():
            S.tab = i
        return btn((px + 30) + (i * 170), py + 70, 160, 36, n, _cbalda_39, True, "#0891b2" if (S.tab == i) else "#94a3b8")
    ["Melee weapons", "Water guns"].forEach(_cbalda_38)
    if S.tab == 0:
        const per = 4
        const pages = Math.ceil(MELEE_ORDER.length / per)
        S.mpage = clamp(S.mpage or 0, 0, pages - 1)
        @arrow
        def _cbalda_40(k, i):
            M = MELEE[k]
            lv = meleeLv(sv, k)
            own = lv > 0
            y = (py + 112) + (i * 68)
            c.fillStyle = "#f4fcfe"
            g.rr(px + 24, y, pw - 48, 62, 16)
            c.fill()
            c.fillStyle = "#e0f7fb"
            g.rr(px + 34, y + 6, 84, 50, 12)
            c.fill()
            c.save()
            c.translate(px + 40, y + 31)
            meleeSprite(c, k, 66, Math.max(1, lv))
            c.restore()
            eq = (sv.melee == k) or ((k == "noodle") and (not MELEE[sv.melee]))
            c.textAlign = "left"
            c.fillStyle = "#0c2f3f"
            c.font = g.font(700, 16)
            label = M.name + (((("  Lv " + lv) + "/") + meleeMax(k)) if own else "")
            c.fillText(label, px + 130, y + 24)
            c.fillStyle = "#64748b"
            c.font = "500 12.5px Inter, system-ui, sans-serif"
            c.fillText(M.desc, px + 130, y + 45)
            dmgTxt = Math.round((14 + ((Math.max(1, lv) - 1) * 9)) if (k == "noodle") else (M.dmg * (1 + (0.4 * (Math.max(1, lv) - 1)))))
            c.fillStyle = "#0891b2"
            c.font = "600 12px Inter, system-ui, sans-serif"
            nw = c.measureText(label).width
            c.font = g.font(700, 16)
            w2 = c.measureText(label).width
            c.font = "600 12px Inter, system-ui, sans-serif"
            c.fillText((("dmg " + dmgTxt) + " · reach ") + ((64 + ((Math.max(1, lv) - 1) * 10)) if (k == "noodle") else (M.reach + ((Math.max(1, lv) - 1) * 8))), ((px + 130) + w2) + 14, y + 24)
            if not own:
                @arrow
                def _cbalda_41():
                    sv.coins -= M.price
                    sv.melees[k] = 1
                    sv.melee = k
                    save(S)
                    g.tone(880, 0.2, "sine", 0.07)
                btn((px + pw) - 190, y + 14, 150, 34, "Buy  " + M.price, _cbalda_41, sv.coins >= M.price)
            else:
                @arrow
                def _cbalda_42():
                    sv.melee = k
                    save(S)
                    g.tone(520, 0.06, "triangle", 0.05)
                btn((px + pw) - 340, y + 14, 100, 34, "Equipped" if eq else "Equip", _cbalda_42, not eq, "#0891b2")
                if lv < meleeMax(k):
                    const cost = meleeUp(sv, k)
                    @arrow
                    def _cbalda_43():
                        sv.coins -= cost
                        if k == "noodle":
                            sv.noodle += 1
                        else:
                            sv.melees[k] = lv + 1
                        save(S)
                        g.tone(760, 0.2, "sine", 0.07)
                    btn((px + pw) - 230, y + 14, 190, 34, "Upgrade  " + cost, _cbalda_43, sv.coins >= cost)
                else:
                    c.fillStyle = "#f97316"
                    c.font = g.font(700, 14)
                    c.textAlign = "right"
                    c.fillText("Max level", (px + pw) - 44, y + 36)
        MELEE_ORDER.slice(S.mpage * per, (S.mpage * per) + per).forEach(_cbalda_40)
        @arrow
        def _cbalda_44():
            S.mpage = Math.max(0, S.mpage - 1)
        btn(px + 30, py + 392, 110, 34, "< Back", _cbalda_44, S.mpage > 0, "#0891b2")
        @arrow
        def _cbalda_45():
            S.mpage = Math.min(pages - 1, S.mpage + 1)
        btn((px + pw) - 140, py + 392, 110, 34, "More >", _cbalda_45, S.mpage < (pages - 1), "#0891b2")
        c.textAlign = "center"
        c.fillStyle = "#64748b"
        c.font = "600 13px Inter, system-ui, sans-serif"
        c.fillText(((((("Page " + (S.mpage + 1)) + " of ") + pages) + "  ·  ") + MELEE_ORDER.length) + " melee weapons  ·  V switches in a fight", px + (pw / 2), py + 414)
    else:
        const per = 5
        const pages = Math.ceil(ORDER.length / per)
        S.page = clamp(S.page or 0, 0, pages - 1)
        @arrow
        def _cbalda_46(k, i):
            G = gun(sv, k)
            own = not (not sv.guns[k])
            y = (py + 112) + (i * 54)
            c.fillStyle = "#f4fcfe"
            g.rr(px + 24, y, pw - 48, 50, 16)
            c.fill()
            c.fillStyle = "#e0f7fb"
            g.rr(px + 34, y + 5, 58, 40, 12)
            c.fill()
            c.save()
            c.translate((px + 63) - (20 * 0.72), y + 25)
            c.scale(0.72, 0.72)
            modelGun(c, k, g.t, 0, g)
            c.restore()
            c.textAlign = "left"
            c.fillStyle = "#0c2f3f"
            c.font = g.font(700, 16)
            label = G.name + ((("  Lv " + G.lv) + "/4") if own else "")
            nw = c.measureText(label).width
            c.fillText(label, px + 98, y + 21)
            c.fillStyle = "#0891b2"
            c.font = "600 12px Inter, system-ui, sans-serif"
            c.fillText((("damage " + (G.dmg * (G.n or 1)).toFixed(0)) + "  ·  tank ") + G.tank, ((px + 98) + nw) + 14, y + 21)
            c.fillStyle = "#64748b"
            c.font = "500 12.5px Inter, system-ui, sans-serif"
            c.fillText(G.desc, px + 98, y + 40)
            if not own:
                @arrow
                def _cbalda_47():
                    sv.coins -= GUNS[k].price
                    sv.guns[k] = 1
                    sv.gun = k
                    save(S)
                    g.tone(880, 0.2, "sine", 0.07)
                btn((px + pw) - 190, y + 8, 150, 34, "Buy  " + GUNS[k].price, _cbalda_47, sv.coins >= GUNS[k].price)
            else:
                btn((px + pw) - 340, y + 8, 100, 34, "Equipped" if (sv.gun == k) else "Equip", lambda: selectGun(g, k), sv.gun != k, "#0891b2")
                const cost = upCost(k, G.lv)
                if G.lv < 4:
                    @arrow
                    def _cbalda_48():
                        sv.coins -= cost
                        sv.guns[k] += 1
                        save(S)
                        g.tone(760, 0.2, "sine", 0.07)
                    btn((px + pw) - 230, y + 8, 190, 34, "Upgrade  " + cost, _cbalda_48, sv.coins >= cost)
                else:
                    c.fillStyle = "#f97316"
                    c.font = g.font(700, 14)
                    c.textAlign = "right"
                    c.fillText("Max level", (px + pw) - 44, y + 31)
        ORDER.slice(S.page * per, (S.page * per) + per).forEach(_cbalda_46)
        @arrow
        def _cbalda_49():
            S.page = Math.max(0, S.page - 1)
        btn(px + 30, py + 392, 110, 34, "< Back", _cbalda_49, S.page > 0, "#0891b2")
        @arrow
        def _cbalda_50():
            S.page = Math.min(pages - 1, S.page + 1)
        btn((px + pw) - 140, py + 392, 110, 34, "More >", _cbalda_50, S.page < (pages - 1), "#0891b2")
        c.textAlign = "center"
        c.fillStyle = "#64748b"
        c.font = "600 13px Inter, system-ui, sans-serif"
        c.fillText(((((("Page " + (S.page + 1)) + " of ") + pages) + "  ·  ") + ORDER.length) + " water weapons", px + (pw / 2), py + 414)
@arrow
def _cbalda_57(onClose):
    def _cbalda_58(g):
        g.S = newState()
        g.score = 0
    def _cbalda_59(g, k, down):
        S = g.S
        if not down:
            return
        if S.arc:
            const m = {"ArrowLeft": "left", "a": "left", "ArrowRight": "right", "d": "right", "ArrowUp": "up", "w": "up", "ArrowDown": "down", "s": "down", " ": "fire"}
            if m[k]:
                S.arc.P[m[k]] = True
            if k == "e":
                S.arc = None
            elif k == "r":
                S.arc = {"k": S.arc.k, "game": PoolRetro.make(S.arc.k), "P": {}, "paid": False}
            return
        if S.scene == "rest":
            if k == "e":
                const q = nearCab(S)
                if q:
                    startArc(g, q.k)
                elif S.p.y > (H - 70):
                    S.scene = "hub"
                    S.p.x = REST.x + (REST.w / 2)
                    S.p.y = (REST.y + REST.h) + 34
            return
        if (((k == "e") and (S.scene == "hub")) and nearDoor(S)) and (not S.shop):
            S.scene = "rest"
            S.p.x = W / 2
            S.p.y = H - 100
            S.md = False
            return
        if k == "e":
            if S.shop:
                S.shop = False
            elif S.scene == "dive":
                S.dv.exit = True
            elif S.scene == "hub":
                const nb = nearBooth(S)
                if nb:
                    S.shop = True
                    S.shopKind = nb.id
                    S.md = False
                elif poolSpot(S):
                    startDive(g)
        elif k == "z":
            useItem(g, "lemonade")
        elif k == "x":
            useItem(g, "icepop")
        elif k == "c":
            useItem(g, "drink")
        elif k == " ":
            S.swingReq = True
        elif k == "v":
            cycleMelee(g)
        elif k == "q":
            const own = ORDER.filter(lambda q: S.sv.guns[q])
            selectGun(g, own[(own.indexOf(S.sv.gun) + 1) % own.length])
        elif (k >= "0") and (k <= "9"):
            selectGun(g, ORDER[9 if (k == "0") else ((+k) - 1)])
    def _cbalda_60(g, p, e):
        S = g.S
        if S.shop:
            cfor let i = S.ui.length - 1; i >= 0; i -= 1:
                const u = S.ui[i]
                if (((p.x > u.x) and (p.x < (u.x + u.w))) and (p.y > u.y)) and (p.y < (u.y + u.h)):
                    if u.fn:
                        u.fn()
                    return
            S.shop = False
            return
        if e and (e.button == 2):
            S.swingReq = True
        else:
            S.md = True
    def _cbalda_61(g):
        g.S.md = False
    def _cbalda_62(g):
        S = g.S
        if not S.sv:
            Object.assign(S, newState())
        if S.scene == "hub":
            drawHub(g)
        elif S.scene == "dive":
            drawDive(g)
        elif S.scene == "rest":
            drawRest(g)
            if S.arc:
                drawArc(g)
        else:
            drawArena(g)
        @arrow
        def _cbalda_63(q):
            c = g.c
            c.globalAlpha = clamp(q.life * 2, 0, 1)
            c.textAlign = "center"
            c.font = g.font(700, 16)
            c.fillStyle = "#fff"
            c.strokeStyle = q.col
            c.lineWidth = 4
            c.strokeText(q.t, q.x, q.y)
            c.fillText(q.t, q.x, q.y)
            c.globalAlpha = 1
        S.pops.forEach(_cbalda_63)
        if S.shop:
            drawShop(g)
    return window.GameKit.run({"title": ["Pool", "fight"], "sub": "Gear up in the plaza, then fight wave after wave of water-fight rivals!", "bestKey": "vida_fight_best", "unit": " waves", "onClose": onClose, "help": ["Walk with WASD or the arrows  ·  click to shoot  ·  Space or right click swings your melee weapon (V switches it)", "Visit the shops (E) for guns, snacks and gear  ·  dive for coins in the pool  ·  Q or 1-0 switch guns  ·  the gate on the right leads to the arena"], "start": _cbalda_58, "key": _cbalda_59, "down": _cbalda_60, "up": _cbalda_61, "update": update, "draw": _cbalda_62})
window.GameKit.fight = _cbalda_57
