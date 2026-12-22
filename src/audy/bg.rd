# radix: js strict wrap
# Audy (from Vida): the moving dot-matrix background (a white field of dots that drift, ripple, react to the mouse and turn orange while the video plays).
cv = document.getElementById("bg-canvas")
if not cv:
    return
c = cv.getContext("2d")
W = 0
H = 0
dpr = Math.min(2, window.devicePixelRatio or 1)
col = {"r": 6, "g": 182, "b": 212}
target = {"r": 6, "g": 182, "b": 212}
drift = 1
driftT = 1
t = 0
mouse = {"x": -1000, "y": -1000}
waves = []
last = 0
def mode_2(m):
    if m == "orange":
        target.r = 249
        target.g = 115
        target.b = 22
        driftT = -1
    else:
        target.r = 6
        target.g = 182
        target.b = 212
        driftT = 1
def pulse_2(x, y):
    waves.push({"x": W / 2 if x == None else x, "y": H / 2 if y == None else y, "r": 10, "a": 1})
API = (window.VidaBg := {"paused": False, "mode": mode_2, "pulse": pulse_2})
def size():
    W = innerWidth
    H = innerHeight
    cv.width = W * dpr
    cv.height = H * dpr
    cv.style.width = W + "px"
    cv.style.height = H + "px"
    c.setTransform(dpr, 0, 0, dpr, 0, 0)
addEventListener("resize", size)
size()
def on_mousemove(e):
    mouse.x = e.clientX
    mouse.y = e.clientY
addEventListener("mousemove", on_mousemove)
def frame(now):
    requestAnimationFrame(frame)
    if API.paused or document.hidden or now - last < 33:
        return
    last = now
    c.fillStyle = "#ffffff"
    c.fillRect(0, 0, W, H)
    col.r += (target.r - col.r) * 0.08
    col.g += (target.g - col.g) * 0.08
    col.b += (target.b - col.b) * 0.08
    drift += (driftT - drift) * 0.06
    t += 0.018 * 1.6
    cfor let i = waves.length - 1; i >= 0; i -= 1:
        waves[i].r += 22
        waves[i].a -= 0.035
        if waves[i].a <= 0:
            waves.splice(i, 1)
    sp = 28 if W < 640 else 34
    cols = Math.ceil(W / sp) + 2
    rows = Math.ceil(H / sp) + 2
    sy = t * 28 * -drift % sp
    sx = Math.sin(t * 0.5) * 10
    R = Math.round(col.r)
    G = Math.round(col.g)
    B = Math.round(col.b)
    for i in range(-1, cols):
        for j in range(-1, rows):
            x = i * sp + sx + Math.sin(t + j * 0.35 + i * 0.15) * 4.5
            y = j * sp + sy + Math.cos(t + i * 0.35 + j * 0.15) * 4.5
            push = 0
            for w in waves:
                dx = x - w.x
                dy = y - w.y
                d = Math.hypot(dx, dy)
                band = Math.abs(d - w.r)
                if band < 60 and d > 1:
                    imp = (1 - band / 60) * w.a * 12
                    x += dx / d * imp
                    y += dy / d * imp
                    push = Math.max(push, (1 - band / 60) * w.a)
            mx = x - mouse.x
            my = y - mouse.y
            md = Math.hypot(mx, my)
            er = push * 3.2
            ea = push * 0.45
            if md < 130:
                f = 1 - md / 130
                x += mx / (md or 1) * f * 10
                y += my / (md or 1) * f * 10
                er += f * 2.5
                ea += f * 0.35
            pulse = (Math.sin(t * 1.4 + i * 0.5 + j * 0.5) + 1) * 0.5
            c.beginPath()
            c.arc(x, y, 1.5 + pulse * 1.0 + er, 0, 6.2832)
            c.fillStyle = "rgba(" + R + "," + G + "," + B + "," + Math.min(0.9, 0.13 + pulse * 0.14 + ea) + ")"
            c.fill()
requestAnimationFrame(frame)
