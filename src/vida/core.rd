# radix: js strict wrap
# Vida, part 1: the project model, keyframes with easing, undo history, media storage. Everything lives on window.Vida.
V = (window.Vida := {})
def uid_2():
    return Math.random().toString(36).slice(2, 9)
V.uid = uid_2
def clamp_2(v, a, b):
    return Math.max(a, Math.min(b, v))
V.clamp = clamp_2
def lerp_2(a, b, t):
    return a + (b - a) * t
V.lerp = lerp_2
def esc_2(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String("" if s == None else s).replace(regex(r'[&<>"]', "g"), replace_c)
V.esc = esc_2
# ---------- icons (strokes only, one family) ----------
I = {"logo": "<defs><linearGradient id=\"lg\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0\" stop-color=\"#67e8f9\"/><stop offset=\"1\" stop-color=\"#0891b2\"/></linearGradient></defs><rect x=\"2\" y=\"3\" width=\"28\" height=\"26\" rx=\"8\" fill=\"url(#lg)\" stroke=\"none\"/><path d=\"M13 10.5v11l9-5.5z\" fill=\"#ff8a1f\" stroke=\"none\"/>", "undo": "<path d=\"M9 14 4 9l5-5M4 9h10a6 6 0 0 1 0 12h-3\"/>", "redo": "<path d=\"m15 14 5-5-5-5M20 9H10a6 6 0 0 0 0 12h3\"/>", "size": "<rect x=\"3\" y=\"5\" width=\"18\" height=\"14\" rx=\"2\"/><path d=\"M7 9v6M17 9v6\"/>", "open": "<path d=\"M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z\"/>", "hub": "<ellipse cx=\"12\" cy=\"6\" rx=\"7\" ry=\"3\"/><path d=\"M5 6v6c0 1.7 3.1 3 7 3s7-1.3 7-3V6M5 12v6c0 1.7 3.1 3 7 3s7-1.3 7-3v-6\"/>", "save": "<path d=\"M5 4h11l3 3v13H5z\"/><path d=\"M8 4v5h7V4M8 20v-6h8v6\"/>", "export": "<path d=\"M12 4v11M7 9l5-5 5 5M5 20h14\"/>", "play": "<path d=\"M7 4.5v15l12-7.5z\"/>", "pause": "<rect x=\"6\" y=\"5\" width=\"4\" height=\"14\" rx=\"1\"/><rect x=\"14\" y=\"5\" width=\"4\" height=\"14\" rx=\"1\"/>", "fullscreen": "<path d=\"M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5\"/>", "fsexit": "<path d=\"M9 4v5H4M15 4v5h5M9 20v-5H4M15 20v-5h5\"/>", "start": "<path d=\"M6 5v14M19 5l-9 7 9 7z\"/>", "end": "<path d=\"M18 5v14M5 5l9 7-9 7z\"/>", "stepb": "<path d=\"m15 6-6 6 6 6\"/>", "stepf": "<path d=\"m9 6 6 6-6 6\"/>", "loop": "<path d=\"M17 2l4 4-4 4M3 11V9a3 3 0 0 1 3-3h15M7 22l-4-4 4-4M21 13v2a3 3 0 0 1-3 3H3\"/>", "hand": "<path d=\"M8 13V6.5a1.5 1.5 0 0 1 3 0V11M11 10V5a1.5 1.5 0 0 1 3 0v5.5M14 10.5V6.5a1.5 1.5 0 0 1 3 0V13M17 9.5a1.5 1.5 0 0 1 3 0V15a6 6 0 0 1-6 6h-1.5a6 6 0 0 1-4.6-2.2L4.5 15a1.6 1.6 0 0 1 2.4-2.1L8 14\"/>", "target": "<circle cx=\"12\" cy=\"12\" r=\"8\"/><circle cx=\"12\" cy=\"12\" r=\"3\"/><path d=\"M12 2v3M12 19v3M2 12h3M19 12h3\"/>", "center": "<rect x=\"4\" y=\"6\" width=\"16\" height=\"12\" rx=\"2\"/><path d=\"M12 9v6M9 12h6\"/>", "actual": "<rect x=\"4\" y=\"4\" width=\"16\" height=\"16\" rx=\"3\"/><path d=\"M10 9l-2 1.5V15M14.5 9.5h1.5v5.5\"/>", "zoomin": "<circle cx=\"11\" cy=\"11\" r=\"6.5\"/><path d=\"m16 16 4.5 4.5M11 8.5v5M8.5 11h5\"/>", "zoomout": "<circle cx=\"11\" cy=\"11\" r=\"6.5\"/><path d=\"m16 16 4.5 4.5M8.5 11h5\"/>", "split": "<path d=\"M12 3v18M7 7l-3 3 3 3M17 7l3 3-3 3\"/>", "copy": "<rect x=\"8\" y=\"8\" width=\"12\" height=\"12\" rx=\"2\"/><path d=\"M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2\"/>", "trash": "<path d=\"M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3\"/>", "plus": "<path d=\"M12 5v14M5 12h14\"/>", "magnet": "<path d=\"M6 3v8a6 6 0 0 0 12 0V3h-4v8a2 2 0 0 1-4 0V3zM6 7h4M14 7h4\"/>", "key": "<path d=\"m12 3 8 9-8 9-8-9z\"/>", "upload": "<path d=\"M12 16V4M7 9l5-5 5 5M4 20h16\"/>", "video": "<rect x=\"3\" y=\"6\" width=\"13\" height=\"12\" rx=\"2\"/><path d=\"m16 10 5-3v10l-5-3\"/>", "image": "<rect x=\"3.5\" y=\"5\" width=\"17\" height=\"14\" rx=\"2.5\"/><circle cx=\"9\" cy=\"10\" r=\"1.6\"/><path d=\"m4 17 5-4 4 3 3-2 4 3\"/>", "audio": "<path d=\"M4 10v4M8 7v10M12 4v16M16 8v8M20 11v2\"/>", "text": "<path d=\"M5 6h14M12 6v13M9 19h6\"/>", "rect": "<rect x=\"4\" y=\"6\" width=\"16\" height=\"12\" rx=\"2\"/>", "circle": "<circle cx=\"12\" cy=\"12\" r=\"8\"/>", "tri": "<path d=\"M12 4 21 20H3z\"/>", "star": "<path d=\"m12 3 2.7 5.8 6.3.8-4.6 4.4 1.2 6.3L12 17.2 6.4 20.3l1.2-6.3L3 9.6l6.3-.8z\"/>", "line": "<path d=\"M4 18 20 6\"/>", "solid": "<rect x=\"3\" y=\"3\" width=\"18\" height=\"18\" rx=\"3\" fill=\"currentColor\" stroke=\"none\"/>", "arrow": "<path d=\"M4 12h15M13 6l6 6-6 6\"/>", "heart": "<path d=\"M12 20s-8-5-8-11a4.5 4.5 0 0 1 8-2.8A4.5 4.5 0 0 1 20 9c0 6-8 11-8 11z\"/>", "check": "<path d=\"m5 12 5 5 9-10\"/>", "eye": "<path d=\"M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z\"/><circle cx=\"12\" cy=\"12\" r=\"3\"/>", "eyeoff": "<path d=\"M3 3l18 18M10 6a9.7 9.7 0 0 1 2-.2c6 0 10 6.2 10 6.2a17 17 0 0 1-3.2 3.7M6.2 7.6A17 17 0 0 0 2 12s4 7 10 7a9.5 9.5 0 0 0 4-.9\"/>", "mute": "<path d=\"M11 5 6 9H3v6h3l5 4zM16 9l5 6M21 9l-5 6\"/>", "vol": "<path d=\"M11 5 6 9H3v6h3l5 4zM16 9a4 4 0 0 1 0 6M19 6a8 8 0 0 1 0 12\"/>", "lock": "<rect x=\"5\" y=\"11\" width=\"14\" height=\"9\" rx=\"2\"/><path d=\"M8 11V8a4 4 0 0 1 8 0v3\"/>", "x": "<path d=\"M6 6l12 12M18 6 6 18\"/>", "curve": "<path d=\"M3 19c5 0 4-14 9-14s4 14 9 14\"/>", "fight": "<path d=\"M4 20L17 7\"/><circle cx=\"19\" cy=\"5\" r=\"2.4\"/><path d=\"M5 6h6M5 10h4\"/>", "echo": "<circle cx=\"9\" cy=\"12\" r=\"5\"/><circle cx=\"15\" cy=\"12\" r=\"5\" stroke-dasharray=\"2 2.5\"/>", "tune": "<path d=\"M3 18c4 0 3-12 8-12s4 12 10 12\"/>", "ripple": "<circle cx=\"12\" cy=\"12\" r=\"2\"/><circle cx=\"12\" cy=\"12\" r=\"6\"/><circle cx=\"12\" cy=\"12\" r=\"10\"/>", "swing": "<circle cx=\"6\" cy=\"5\" r=\"2\"/><path d=\"M6 7c0 8 6 10 12 10\"/><circle cx=\"18\" cy=\"17\" r=\"3\"/>", "ink": "<path d=\"M4 20l4-1 11-11-3-3L5 16z\"/><path d=\"M14 6l3 3\"/>", "mine": "<circle cx=\"12\" cy=\"12\" r=\"5\"/><path d=\"M12 3v3M12 18v3M3 12h3M18 12h3M6 6l2 2M16 16l2 2M18 6l-2 2M8 16l-2 2\"/>", "beat": "<path d=\"M9 18V6l10-2v12\"/><circle cx=\"6\" cy=\"18\" r=\"3\"/><circle cx=\"16\" cy=\"16\" r=\"3\"/>", "stack": "<rect x=\"6\" y=\"15\" width=\"12\" height=\"5\" rx=\"2\"/><rect x=\"8\" y=\"9\" width=\"10\" height=\"5\" rx=\"2\"/><rect x=\"5\" y=\"3\" width=\"9\" height=\"5\" rx=\"2\"/>", "code": "<path d=\"M8 7l-5 5 5 5M16 7l5 5-5 5M14 4l-4 16\"/>", "memory": "<rect x=\"3\" y=\"4\" width=\"8\" height=\"8\" rx=\"2\"/><rect x=\"13\" y=\"12\" width=\"8\" height=\"8\" rx=\"2\"/><path d=\"M13 7h8M3 17h8\"/>", "duck": "<circle cx=\"10\" cy=\"8\" r=\"4\"/><path d=\"M14 8l5 1.5-5 1.5M4 19c0-4 3.5-6 7-6s7 2 7 6z\"/>", "slide": "<path d=\"M4 4c9 0 3 8 8 8s-2 8 8 8\"/><path d=\"M4 9c5 0 2 6 5 6\"/>", "hop": "<rect x=\"4\" y=\"15\" width=\"16\" height=\"5\" rx=\"2.5\"/><path d=\"M12 12V4M8 8l4-4 4 4\"/>", "cannon": "<path d=\"M3 9h11M6 9v11M14 9l7 3M3 20h18\"/><circle cx=\"9\" cy=\"5\" r=\"2\"/>", "bucket": "<path d=\"M5 9h14l-2 11H7z\"/><path d=\"M5 9c0-2 3-3 7-3s7 1 7 3\"/><path d=\"M12 3v3\"/>", "drop": "<path d=\"M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z\"/><path d=\"M9.5 14.5a2.6 2.6 0 0 0 2.5 2.5\"/>", "cup": "<path d=\"M6 5h12l-1.6 15H7.6z\"/><path d=\"M9 11h6M13 5l3-3\"/>", "dodge": "<circle cx=\"9\" cy=\"14\" r=\"6\"/><path d=\"M3 14h12M9 8v12M17 7l4-2M18 12h4M17 17l4 2\"/>", "swim": "<circle cx=\"17\" cy=\"6\" r=\"2.4\"/><path d=\"M4 19c2-1.4 3.5-1.4 5.5 0s3.5 1.4 5.5 0 3.5-1.4 5.5 0M5 14l5-3.5 3.5 2.5 3-2\"/>", "ball": "<circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"M3.5 8.5c4 1.2 8 1.2 17 0M3.5 15.5c4-1.2 8-1.2 17 0M12 3c-3 4-3 14 0 18\"/>", "gradient": "<rect x=\"3.5\" y=\"3.5\" width=\"17\" height=\"17\" rx=\"4.5\"/><g fill=\"currentColor\" stroke=\"none\"><circle cx=\"8\" cy=\"8\" r=\".7\"/><circle cx=\"12\" cy=\"8\" r=\"1\"/><circle cx=\"16\" cy=\"8\" r=\"1.3\"/><circle cx=\"8\" cy=\"12\" r=\"1\"/><circle cx=\"12\" cy=\"12\" r=\"1.35\"/><circle cx=\"16\" cy=\"12\" r=\"1.7\"/><circle cx=\"8\" cy=\"16\" r=\"1.3\"/><circle cx=\"12\" cy=\"16\" r=\"1.7\"/><circle cx=\"16\" cy=\"16\" r=\"2.1\"/></g>", "motion": "<path d=\"M3 17c4 0 4-10 9-10s5 10 9 10\"/><circle cx=\"3\" cy=\"17\" r=\"1.4\"/><circle cx=\"21\" cy=\"17\" r=\"1.4\"/>"}
def icon_2(n):
    return "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\">" + (I[n] or "") + "</svg>"
V.icon = icon_2
def icon32_2(n):
    return "<svg viewBox=\"0 0 32 32\" aria-hidden=\"true\">" + (I[n] or "") + "</svg>"
V.icon32 = icon32_2
V.ICONS = I
# ---------- easing: the shape of the change between two keyframes ----------
def bounce(t):
    n = 7.5625
    d = 2.75
    if t < 1 / d:
        return n * t * t
    if t < 2 / d:
        return n * (t -= 1.5 / d) * t + 0.75
    if t < 2.5 / d:
        return n * (t -= 2.25 / d) * t + 0.9375
    return n * (t -= 2.625 / d) * t + 0.984375
def linear_2(t):
    return t
def ease_in(t):
    return t * t * t
def ease_out(t):
    return 1 - Math.pow(1 - t, 3)
def ease_in_out(t):
    return 4 * t * t * t if t < 0.5 else 1 - Math.pow(-2 * t + 2, 3) / 2
def back_out(t):
    c1 = 1.70158
    c3 = c1 + 1
    return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2)
def back_in(t):
    c1 = 1.70158
    c3 = c1 + 1
    return c3 * t * t * t - c1 * t * t
def elastic_2(t):
    return t if t == 0 or t == 1 else Math.pow(2, -10 * t) * Math.sin((t * 10 - 0.75) * (2 * Math.PI / 3)) + 1
def hold_2(t):
    return 1 if t >= 1 else 0
V.EASE = {"linear": linear_2, "easeIn": ease_in, "easeOut": ease_out, "easeInOut": ease_in_out, "backOut": back_out, "backIn": back_in, "bounce": bounce, "elastic": elastic_2, "hold": hold_2}
V.EASE_NAMES = [["linear", "Linear"], ["easeIn", "Ease in"], ["easeOut", "Ease out"], ["easeInOut", "Ease in-out"], ["backOut", "Overshoot"], ["backIn", "Anticipate"], ["bounce", "Bounce"], ["elastic", "Elastic"], ["hold", "Hold"]]
# more named curves
TAU = Math.PI * 2
c2 = 1.70158 * 1.525
def sine_in(t):
    return 1 - Math.cos(t * Math.PI / 2)
def sine_out(t):
    return Math.sin(t * Math.PI / 2)
def sine_in_out(t):
    return -(Math.cos(Math.PI * t) - 1) / 2
def expo_in(t):
    return 0 if t == 0 else Math.pow(2, 10 * t - 10)
def expo_out(t):
    return 1 if t == 1 else 1 - Math.pow(2, -10 * t)
def circ_in(t):
    return 1 - Math.sqrt(1 - t * t)
def circ_out(t):
    return Math.sqrt(1 - (t - 1) * (t - 1))
def smooth_2(t):
    return t * t * t * (t * (6 * t - 15) + 10)
def back_in_out(t):
    return Math.pow(2 * t, 2) * ((c2 + 1) * 2 * t - c2) / 2 if t < 0.5 else (Math.pow(2 * t - 2, 2) * ((c2 + 1) * (2 * t - 2) + c2) + 2) / 2
def bounce_in(t):
    return 1 - bounce(1 - t)
Object.assign(V.EASE, {"sineIn": sine_in, "sineOut": sine_out, "sineInOut": sine_in_out, "expoIn": expo_in, "expoOut": expo_out, "circIn": circ_in, "circOut": circ_out, "smooth": smooth_2, "backInOut": back_in_out, "bounceIn": bounce_in})
# curves with settings (each key keeps its own settings in key.ep). ps = [setting, label, min, max, step]
def cubic(x1, y1, x2, y2):
    cx = 3 * x1
    bx = 3 * (x2 - x1) - cx
    ax = 1 - cx - bx
    cy = 3 * y1
    by = 3 * (y2 - y1) - cy
    ay = 1 - cy - by
    def X(s):
        return ((ax * s + bx) * s + cx) * s
    def Y(s):
        return ((ay * s + by) * s + cy) * s
    def fn_t(t):
        if t <= 0:
            return 0
        if t >= 1:
            return 1
        lo = 0
        hi = 1
        s = t
        cfor let i = 0; i < 28; i += 1:
            x = X(s)
            if Math.abs(x - t) < 1e-5:
                break
            if x < t:
                lo = s
            else:
                hi = s
            s = (lo + hi) / 2
        return Y(s)
    return fn_t
def triWave(p):
    return 2 / Math.PI * Math.asin(Math.sin(TAU * p))
def warp(p, sk):
    return Math.pow(p, Math.pow(2, sk * 1.5))
def fn_2(u, p):
    if u <= 0 or u >= 1:
        return u
    n = Math.max(1, Math.round(1 / Math.max(0.05, p.wl)))
    ph = u * n
    q = warp(ph - Math.floor(ph), p.skew)
    return u + p.amp * V.lerp(triWave(q), Math.sin(TAU * q), p.round)
def fn_3(u, p):
    if u <= 0 or u >= 1:
        return 0
    n = Math.max(1, Math.round(1 / Math.max(0.05, p.wl)))
    ph = u * n
    q = warp(ph - Math.floor(ph), p.skew)
    return V.lerp(1 - Math.abs(2 * q - 1), 0.5 - 0.5 * Math.cos(TAU * q), p.round)
def fn_4(u, p):
    # Cyclic wave (like Alight Motion's Cyclic graph): ONE cycle is drawn by hand (a rise to a peak, then a fall back to the start) and it repeats across the whole stretch between the two keyframes.
    # period = how much of the stretch one cycle takes; peak = where in the cycle the top is; amp = how high the top goes; rx/ry and fx/fy = the two handles of the rise curve and of the fall curve (bezier handles)
    per = Math.max(0.03, p.period)
    pk = Math.min(0.97, Math.max(0.03, p.peak))
    if u <= 0:
        return 0
    ph = Math.min(u, 0.999999) / per
    q = ph - Math.floor(ph)
    if q <= pk:
        return p.amp * cubic(p.rx1, p.ry1, p.rx2, p.ry2)(q / pk)
    return p.amp * (1 - cubic(p.fx1, p.fy1, p.fx2, p.fy2)((q - pk) / (1 - pk)))
def fn_5(u, p):
    return cubic(p.x1, p.y1, p.x2, p.y2)(u)
def fn_6(u, p):
    if u <= 0:
        return 0
    if u >= 1:
        return 1
    k = p.damp * 10 + 2
    w = p.freq * TAU
    def raw(x):
        return 1 - Math.exp(-k * x) * Math.cos(w * x)
    return raw(u) + (1 - raw(1)) * u * u
def fn_7(u, p):
    return 1 if u >= 1 else Math.floor(u * Math.round(p.n)) / Math.round(p.n)
def fn_8(u, p):
    e = p.p
    m = Math.round(p.mode)
    return Math.pow(u, e) if m == 0 else (1 - Math.pow(1 - u, e) if m == 1 else (0.5 * Math.pow(2 * u, e) if u < 0.5 else 1 - 0.5 * Math.pow(2 - 2 * u, e)))
V.EASE_TYPES = {"wave": {"label": "Wave wiggle", "def": {"amp": 0.25, "wl": 0.5, "round": 1, "skew": 0}, "ps": [["amp", "Wave height", -1, 1, 0.01], ["wl", "Wavelength", 0.1, 1, 0.01], ["round", "Roundness", 0, 1, 0.01], ["skew", "Skew", -1, 1, 0.01]], "fn": fn_2}, "waveloop": {"label": "Wave loop", "def": {"wl": 0.5, "round": 1, "skew": 0}, "ps": [["wl", "Wavelength", 0.1, 1, 0.01], ["round", "Roundness", 0, 1, 0.01], ["skew", "Skew", -1, 1, 0.01]], "fn": fn_3}, "cyclic": {"label": "Cyclic wave", "def": {"period": 0.45, "peak": 0.71, "amp": 1, "rx1": 0.42, "ry1": 0, "rx2": 0.58, "ry2": 1, "fx1": 0.2, "fy1": 0, "fx2": 0.8, "fy2": 1}, "ps": [["period", "Cycle length", 0.05, 1, 0.01], ["peak", "Peak position", 0.05, 0.95, 0.01], ["amp", "Peak height", -2, 3, 0.01]], "fn": fn_4}, "bezier": {"label": "Custom curve", "def": {"x1": 0.25, "y1": 0.1, "x2": 0.25, "y2": 1}, "ps": [["x1", "Handle 1 X", 0, 1, 0.01], ["y1", "Handle 1 Y", -1, 2, 0.01], ["x2", "Handle 2 X", 0, 1, 0.01], ["y2", "Handle 2 Y", -1, 2, 0.01]], "fn": fn_5}, "spring": {"label": "Spring", "def": {"damp": 0.4, "freq": 3}, "ps": [["damp", "Damping", 0.05, 1, 0.01], ["freq", "Bounces", 1, 8, 0.1]], "fn": fn_6}, "steps": {"label": "Steps", "def": {"n": 5}, "ps": [["n", "Steps", 2, 20, 1]], "fn": fn_7}, "power": {"label": "Power", "def": {"p": 3, "mode": 2}, "ps": [["p", "Strength", 1, 8, 0.1], ["mode", "Mode (0 in, 1 out, 2 both)", 0, 2, 1]], "fn": fn_8}}
# Quad, Cubic, Quart and Quint: in, out and in-out (Ease in, Ease out and Ease in-out above are the cubic ones, so nothing saved changes)
def each_2([n, p]):
    def fn_t_2(t):
        return Math.pow(t, p)
    V.EASE[n + "In"] = fn_t_2
    def fn_t_3(t):
        return 1 - Math.pow(1 - t, p)
    V.EASE[n + "Out"] = fn_t_3
    def fn_t_4(t):
        return Math.pow(2, p - 1) * Math.pow(t, p) if t < 0.5 else 1 - Math.pow(-2 * t + 2, p) / 2
    V.EASE[n + "InOut"] = fn_t_4
[["quad", 2], ["cubic", 3], ["quart", 4], ["quint", 5]].forEach(each_2)
# the same curves as bezier handles [x1, y1, x2, y2]: this is what lets you grab a preset's handles and bend it into your own curve
V.EASE_BEZ = {"linear": [0, 0, 1, 1], "easeIn": [0.32, 0, 0.67, 0], "easeOut": [0.33, 1, 0.68, 1], "easeInOut": [0.65, 0, 0.35, 1], "quadIn": [0.11, 0, 0.5, 0], "quadOut": [0.5, 1, 0.89, 1], "quadInOut": [0.45, 0, 0.55, 1], "cubicIn": [0.32, 0, 0.67, 0], "cubicOut": [0.33, 1, 0.68, 1], "cubicInOut": [0.65, 0, 0.35, 1], "quartIn": [0.5, 0, 0.75, 0], "quartOut": [0.25, 1, 0.5, 1], "quartInOut": [0.76, 0, 0.24, 1], "quintIn": [0.64, 0, 0.78, 0], "quintOut": [0.22, 1, 0.36, 1], "quintInOut": [0.83, 0, 0.17, 1], "sineIn": [0.12, 0, 0.39, 0], "sineOut": [0.61, 1, 0.88, 1], "sineInOut": [0.37, 0, 0.63, 1], "expoIn": [0.7, 0, 0.84, 0], "expoOut": [0.16, 1, 0.3, 1], "circIn": [0.55, 0, 1, 0.45], "circOut": [0, 0.55, 0.45, 1], "backIn": [0.36, 0, 0.66, -0.56], "backOut": [0.34, 1.56, 0.64, 1], "backInOut": [0.68, -0.6, 0.32, 1.6], "smooth": [0.5, 0, 0.5, 1]}
# how the dropdown groups and colors them: In curves draw orange, Out curves cyan, In-out half and half
V.EASE_GROUPS = [["Basic", ["linear", "hold"], ""], ["In", ["easeIn", "quadIn", "cubicIn", "quartIn", "quintIn", "sineIn", "expoIn", "circIn", "backIn", "bounceIn"], "in"], ["Out", ["easeOut", "quadOut", "cubicOut", "quartOut", "quintOut", "sineOut", "expoOut", "circOut", "backOut", "bounce", "elastic"], "out"], ["In and out", ["easeInOut", "quadInOut", "cubicInOut", "quartInOut", "quintInOut", "sineInOut", "backInOut", "smooth"], "inout"], ["Shape it yourself", ["bezier", "cyclic", "power", "spring", "steps", "wave", "waveloop"], ""]]
def ease_params(k):
    return Object.assign({}, (V.EASE_TYPES[k.e] or {"def": {}}).def, k.ep or {})
V.easeParams = ease_params
def ease_fn(k):
    t = V.EASE_TYPES[k.e]
    if t:
        p = V.easeParams(k)
        def fn_u(u):
            return t.fn(u, p)
        return fn_u
    return V.EASE[k.e] or V.EASE.easeInOut
V.easeFn = ease_fn
def map_n(n):
    return [n, V.EASE_TYPES[n].label]
V.EASE_NAMES = V.EASE_NAMES.concat([["cyclic", "Cyclic wave"], ["quadIn", "Quad in"], ["quadOut", "Quad out"], ["quadInOut", "Quad in-out"], ["cubicIn", "Cubic in"], ["cubicOut", "Cubic out"], ["cubicInOut", "Cubic in-out"], ["quartIn", "Quart in"], ["quartOut", "Quart out"], ["quartInOut", "Quart in-out"], ["quintIn", "Quint in"], ["quintOut", "Quint out"], ["quintInOut", "Quint in-out"]]).concat([["sineIn", "Sine in"], ["sineOut", "Sine out"], ["sineInOut", "Sine in-out"], ["expoIn", "Expo in"], ["expoOut", "Expo out"], ["circIn", "Circle in"], ["circOut", "Circle out"], ["smooth", "Extra smooth"], ["backInOut", "Overshoot both"], ["bounceIn", "Bounce in"]]).concat(Object.keys(V.EASE_TYPES).map(map_n))
# ---------- clips and keyframes ----------
# A clip's animatable numbers: x, y (center, in canvas pixels), sc (scale), rot (degrees), op (opacity 0..1).
V.PROPS = {"x": {"label": "Position X", "def": 0, "step": 1}, "y": {"label": "Position Y", "def": 0, "step": 1}, "sc": {"label": "Scale", "def": 1, "step": 0.01}, "sx": {"label": "Scale X", "def": 1, "step": 0.01}, "sy": {"label": "Scale Y", "def": 1, "step": 0.01}, "w": {"label": "Width", "def": 100, "step": 1}, "h": {"label": "Height", "def": 100, "step": 1}, "rot": {"label": "Rotation", "def": 0, "step": 1}, "op": {"label": "Opacity", "def": 1, "step": 0.01}}
# the camera (one per video, a layer on the timeline): move, zoom, rotate and filter the whole picture, every number can have keyframes
Object.assign(V.PROPS, {"cx": {"label": "Move X", "def": 0, "step": 1}, "cy": {"label": "Move Y", "def": 0, "step": 1}, "cz": {"label": "Zoom", "def": 1, "step": 0.01}, "cr": {"label": "Rotation", "def": 0, "step": 0.5}, "cb": {"label": "Brightness", "def": 1, "step": 0.01}, "cc": {"label": "Contrast", "def": 1, "step": 0.01}, "cs": {"label": "Saturation", "def": 1, "step": 0.01}, "cbl": {"label": "Blur", "def": 0, "step": 0.5}, "ch": {"label": "Hue turn", "def": 0, "step": 1}})
# the Media numbers (speed, sound filters, volume, corners) live on the clip itself; a filter that is off counts as the far end of its range
Object.assign(V.PROPS, {"speed": {"label": "Speed", "def": 1, "step": 0.05}, "hp": {"label": "High-pass", "def": 20, "step": 1, "log": True}, "lp": {"label": "Low-pass", "def": 20000, "step": 1, "log": True}, "vol": {"label": "Volume", "def": 1, "step": 0.05}, "round": {"label": "Corners", "def": 0, "step": 1}})
def speed_2(c):
    return 1 if c.speed == None else c.speed
def hp_2(c):
    return c.hp or V.FILTER_MIN
def lp_2(c):
    return c.lp or V.FILTER_MAX
def vol_2(c):
    return 1 if c.vol == None else c.vol
def round_2(c):
    return c.round or 0
V.MEDIA = {"speed": speed_2, "hp": hp_2, "lp": lp_2, "vol": vol_2, "round": round_2}
# Color and blur live in clip.fx. Their keyframes are named fx_ so they never mix with the camera's own brightness and blur
V.FXKEYS = [["Brightness", "brightness", 0, 2, 0.01], ["Contrast", "contrast", 0, 2, 0.01], ["Saturation", "saturate", 0, 3, 0.01], ["Blur", "blur", 0, 30, 0.5], ["Hue", "hue", -180, 180, 1], ["Black and white", "grayscale", 0, 1, 0.01], ["Sepia", "sepia", 0, 1, 0.01], ["Invert", "invert", 0, 1, 0.01]]
def each_3([label, k, lo, hi, step]):
    def_ = 1 if k == "brightness" or k == "contrast" or k == "saturate" else 0
    V.PROPS["fx_" + k] = {"label": label, "def": def_, "step": step}
    def fn_c(c):
        return c.fx[k] if c.fx and c.fx[k] != None else def_
    V.MEDIA["fx_" + k] = fn_c
V.FXKEYS.forEach(each_3)
# the color and blur a clip has at clip-local time tl
def fx_at(clip, tl):
    def any_f(f):
        return V.kfList(clip, "fx_" + f[1]).length
    if not clip.kf or not V.FXKEYS.some(any_f):
        return clip.fx
    o = Object.assign({}, clip.fx)
    js(r"""V.FXKEYS.forEach(([, k, lo, hi]) => { if (V.kfList(clip, 'fx_' + k).length) o[k] = Math.min(hi, Math.max(lo, V.valueAt(clip, 'fx_' + k, tl))); });""")
    return o
V.fxAt = fx_at
def base_2(clip, prop):
    return V.MEDIA[prop](clip) if V.MEDIA[prop] else (clip.shape[prop] if (prop == "w" or prop == "h") and clip.shape else (clip.p[prop] if clip.p[prop] != None else V.PROPS[prop].def))
V.base = base_2
def kf_list(clip, prop):
    return clip.kf and clip.kf[prop] or []
V.kfList = kf_list
# value of a property at clip-local time tl: between the two keyframes around it, shaped by the easing of the earlier key
def value_at(clip, prop, tl):
    ks = V.kfList(clip, prop)
    if not ks.length:
        return V.base(clip, prop)
    if tl <= ks[0].t:
        return ks[0].v
    last = ks[ks.length - 1]
    if tl >= last.t:
        return last.v
    cfor let i = 0; i < ks.length - 1; i += 1:
        a = ks[i]
        b = ks[i + 1]
        if tl >= a.t and tl <= b.t:
            u = (tl - a.t) / Math.max(1e-6, b.t - a.t)
            e = V.easeFn(a)(u)
            return a.v * Math.pow(b.v / a.v, e) if V.PROPS[prop] and V.PROPS[prop].log and a.v > 0 and b.v > 0 else V.lerp(a.v, b.v, e)
    return last.v
V.valueAt = value_at
# where in the file a clip is at clip-local time tl. With Speed keyframes the speed changes along the way, so it is added up in small steps
def speed_at(clip, tl):
    v = V.valueAt(clip, "speed", tl)
    return Math.min(8, Math.max(0, v)) if isFinite(v) else 1
V.speedAt = speed_at
# 0 holds one frame still
travel = WeakMap()
STEP = 1 / 60
def src_time(clip, tl):
    ks = V.kfList(clip, "speed")
    at = clip.in or 0
    if not ks.length:
        return at + tl * clip.speed
    if tl <= 0:
        return at + tl * V.speedAt(clip, 0)
    sig = JSON.stringify(ks)
    m = travel.get(clip)
    if not m or m.sig != sig:
        travel.set(clip, (m := {"sig": sig, "sum": [0]}))
    n = Math.floor(Math.min(tl, 36000) / STEP)
    while m.sum.length <= n:
        i = m.sum.length - 1
        m.sum.push(m.sum[i] + V.speedAt(clip, (i + 0.5) * STEP) * STEP)
    return at + m.sum[n] + V.speedAt(clip, tl) * (tl - n * STEP)
V.srcTime = src_time
def key_at(clip, prop, tl, eps):
    def find_k(k):
        return Math.abs(k.t - tl) <= (eps or 0.5 / V.proj.fps)
    return V.kfList(clip, prop).find(find_k)
V.keyAt = key_at
# Position X and Position Y keyframe together: one diamond makes, moves and removes both
TWIN = {"x": "y", "y": "x", "cx": "cy", "cy": "cx"}
V.TWIN = TWIN
def set_key(clip, prop, tl, v, e, solo):
    clip.kf = clip.kf or {}
    ks = (clip.kf[prop] := clip.kf[prop] or [])
    ex = V.keyAt(clip, prop, tl)
    let k
    if ex:
        ex.v = v
        if e:
            ex.e = e
        k = ex
    else:
        k = {"t": Math.max(0, tl), "v": v, "e": e or "easeInOut"}
        ks.push(k)
        def compare_a(a, b):
            return a.t - b.t
        ks.sort(compare_a)
    tw = TWIN[prop]
    if tw and not solo:
        o = V.keyAt(clip, tw, k.t)
        if not o:
            V.setKey(clip, tw, k.t, V.valueAt(clip, tw, k.t), k.e, True)
        elif e:
            o.e = e
    return k
V.setKey = set_key
def twin_key(clip, prop, k):
    return V.keyAt(clip, TWIN[prop], k.t) if TWIN[prop] else None
V.twinKey = twin_key
def del_key(clip, prop, k, solo):
    tw = not solo and V.twinKey(clip, prop, k)
    ks = V.kfList(clip, prop)
    i = ks.indexOf(k)
    if i >= 0:
        ks.splice(i, 1)
    if not ks.length and clip.kf:
        del clip.kf[prop]
    if tw:
        V.delKey(clip, TWIN[prop], tw, True)
V.delKey = del_key
# the camera belongs to the project: P.camera = { id: 'camera', p: {}, kf: {}, start: 0, dur, on, open }. It acts like a clip that lasts the whole video so the keyframe tools work on it too
V.CAMPROPS = ["cx", "cy", "cz", "cr", "cb", "cc", "cs", "cbl", "ch"]
# the camera is always there (it cannot be deleted); P.camera.layers is a list of camera layers: effects (Zoom Punch, Shake...) that act on the whole picture, each with its own start and length
def cam_2():
    P = V.proj
    if not P.camera:
        P.camera = {"id": "camera", "type": "camera", "p": {}, "kf": {}, "start": 0, "dur": 1, "on": True, "open": True}
    if not P.camera.layers:
        P.camera.layers = []
    P.camera.dur = Math.max(1, V.endTime())
    return P.camera
V.cam = cam_2
# the camera at time T: null when it does nothing (no camera, switched off, or every number still at its normal value)
def cam_at(T):
    c = V.proj.camera
    if not c or c.on == False:
        return None
    v = {}
    def each_k(k):
        v[k] = V.valueAt(c, k, T)
    V.CAMPROPS.forEach(each_k)
    st = {"x": -v.cx or 0, "y": -v.cy or 0, "z": Math.max(0.05, v.cz), "r": v.cr, "b": v.cb, "c": v.cc, "s": v.cs, "bl": Math.max(0, v.cbl), "h": v.ch}
    return st if st.x or st.y or st.z != 1 or st.r or st.b != 1 or st.c != 1 or st.s != 1 or st.bl or st.h else None
V.camAt = cam_at
def default_fx():
    return {"brightness": 1, "contrast": 1, "saturate": 1, "blur": 0, "hue": 0, "grayscale": 0, "sepia": 0, "invert": 0}
V.defaultFx = default_fx
def make_clip(type, o):
    P = V.proj
    c = {"id": V.uid(), "type": type, "track": 0, "start": 0, "dur": 3, "in": 0, "speed": 1, "vol": 1, "p": {"x": P.w / 2, "y": P.h / 2, "sc": 1, "rot": 0, "op": 1}, "kf": {}, "fx": V.defaultFx(), "fadeIn": 0, "fadeOut": 0, "animIn": "none", "animOut": "none", "animDur": 0.6, "loopAnim": "none", "blend": "source-over", "name": ""}
    return Object.assign(c, o or {})
V.makeClip = make_clip
def end_time():
    def reduce_m(m, c):
        return Math.max(m, c.start + c.dur)
    return V.proj.clips.reduce(reduce_m, 0)
V.endTime = end_time
def clip_of(id):
    def find_c(c):
        return c.id == id
    return V.proj.clips.find(find_c)
V.clipOf = clip_of
# ---------- the project ----------
V.assets = {}
# id -> { id, name, type, blob, url, w, h, dur, thumb }
def new_project(o):
    return {"name": "Untitled video", "w": 1280, "h": 720, "fps": 30, "bg": "#05080d", "tracks": [{"id": V.uid(), "name": "Layer 3"}, {"id": V.uid(), "name": "Layer 2"}, {"id": V.uid(), "name": "Layer 1"}, {"id": V.uid(), "name": "Audio"}], "clips": [], **(o or {})}
V.newProject = new_project
V.proj = V.newProject()
V.SIZES = [["1280 × 720", 1280, 720, "HD landscape"], ["1920 × 1080", 1920, 1080, "Full HD"], ["1080 × 1920", 1080, 1920, "Vertical (Reels, Shorts, TikTok)"], ["1080 × 1080", 1080, 1080, "Square"], ["1080 × 1350", 1080, 1350, "Portrait post"], ["854 × 480", 854, 480, "Small and fast"]]
# ---------- undo and redo: JSON snapshots of the project (the media files stay where they are) ----------
V.hist = []
V.histI = -1
def snap_2():
    j = JSON.stringify(V.proj)
    if V.hist[V.histI] == j:
        return
    V.hist = V.hist.slice(0, V.histI + 1)
    V.hist.push(j)
    if V.hist.length > 120:
        V.hist.shift()
    V.histI = V.hist.length - 1
    if V.onHist:
        V.onHist()
V.snap = snap_2
def undo_2():
    return V.goHist(-1)
V.undo = undo_2
def redo_2():
    return V.goHist(1)
V.redo = redo_2
def go_hist(d):
    i = V.histI + d
    if i < 0 or i >= V.hist.length:
        return
    V.histI = i
    V.proj = JSON.parse(V.hist[i])
    if V.onHist:
        V.onHist()
    if V.onChange:
        V.onChange("hist")
V.goHist = go_hist
# ---------- storage: autosave to IndexedDB so a reload brings everything back ----------
def DB():
    def fn_ok(ok, no):
        r = indexedDB.open("vida", 1)
        def onupgradeneeded_2():
            r.result.createObjectStore("assets", {"keyPath": "id"})
            r.result.createObjectStore("proj")
        r.onupgradeneeded = onupgradeneeded_2
        def onsuccess_2():
            return ok(r.result)
        r.onsuccess = onsuccess_2
        def onerror_2():
            return no(r.error)
        r.onerror = onerror_2
    return Promise(fn_ok)
def tx(db, st, mode, f):
    def fn_ok_2(ok, no):
        t = db.transaction(st, mode)
        s = t.objectStore(st)
        r = f(s)
        def oncomplete_2():
            return ok(r and r.result)
        t.oncomplete = oncomplete_2
        def onerror_3():
            return no(t.error)
        t.onerror = onerror_3
    return Promise(fn_ok_2)
def save_asset(a):
    def then_db(db):
        def tx_fn_s(s):
            return s.put({"id": a.id, "name": a.name, "type": a.type, "blob": a.blob, "w": a.w, "h": a.h, "dur": a.dur})
        return tx(db, "assets", "readwrite", tx_fn_s)
    def on_error():
        pass
    return DB().then(then_db).catch(on_error)
def del_asset(id):
    def then_db_2(db):
        def tx_fn_s_2(s):
            return s.delete(id)
        return tx(db, "assets", "readwrite", tx_fn_s_2)
    def on_error_2():
        pass
    return DB().then(then_db_2).catch(on_error_2)
def save_proj():
    def then_db_3(db):
        def tx_fn_s_3(s):
            return s.put(JSON.stringify(V.proj), "main")
        return tx(db, "proj", "readwrite", tx_fn_s_3)
    def on_error_3():
        pass
    return DB().then(then_db_3).catch(on_error_3)
def load_2():
    async def then_db_4(db):
        def tx_fn_s_4(s):
            return s.get("main")
        def tx_fn_s_5(s):
            return s.getAll()
        return {"proj": await tx(db, "proj", "readonly", tx_fn_s_4), "assets": await tx(db, "assets", "readonly", tx_fn_s_5)}
    def on_error_4():
        return {"proj": None, "assets": []}
    return DB().then(then_db_4).catch(on_error_4)
def clear_2():
    def then_db_5(db):
        def tx_fn_s_6(s):
            return s.clear()
        def tx_fn_s_7(s):
            return s.clear()
        return Promise.all([tx(db, "assets", "readwrite", tx_fn_s_6), tx(db, "proj", "readwrite", tx_fn_s_7)])
    def on_error_5():
        pass
    return DB().then(then_db_5).catch(on_error_5)
V.store = {"saveAsset": save_asset, "delAsset": del_asset, "saveProj": save_proj, "load": load_2, "clear": clear_2}
saveT = 0
def autosave_2():
    clearTimeout(saveT)
    def later():
        return V.store.saveProj()
    saveT = setTimeout(later, 700)
V.autosave = autosave_2
# ---------- files: a .vida file is JSON with the media inside as data URLs ----------
def toData(blob):
    def fn_ok_3(ok, no):
        r = FileReader()
        def onload_2():
            return ok(r.result)
        r.onload = onload_2
        r.onerror = no
        r.readAsDataURL(blob)
    return Promise(fn_ok_3)
async def to_file():
    def map_c(c):
        return c.asset
    used = Set(V.proj.clips.map(map_c).filter(Boolean))
    assets = []
    for id in Object.keys(V.assets):
        if not used.has(id):
            continue
        a = V.assets[id]
        assets.push({"id": a.id, "name": a.name, "type": a.type, "w": a.w, "h": a.h, "dur": a.dur, "data": await toData(a.blob)})
    def map_c_2(c):
        return c.text and c.text.font
    fnames = V.proj.clips.map(map_c_2).filter(Boolean)
    fonts = RadiiFonts.used(fnames) if window.RadiiFonts else []
    return JSON.stringify({"format": "vida", "v": 1, "project": V.proj, "assets": assets, "fonts": fonts})
V.toFile = to_file
def from_data(data):
    h, b = data.split(",")
    mime = regex(r"data:([^;]+)", "").exec(h)[1]
    bin = atob(b)
    arr = Uint8Array(bin.length)
    cfor let i = 0; i < bin.length; i += 1:
        arr[i] = bin.charCodeAt(i)
    return Blob([arr], {"type": mime})
V.fromData = from_data
