# radix: js wrap
# Pally Shape Kit (Unlicense / CC0): a big box of ready-made shapes in categories. It is the "Shape Kit" button in the first group of the left toolbar;
# click a shape to put it on the page (hold Shift to keep the box open and add several). Every shape here is drawn from scratch as a path
# and is added to PL.SHAPES, so it resizes, takes fills, strokes, effects and gradients, and turns into an editable path with the Node editor.
js("'use strict'")
js(r"""var PL = window.PL = window.PL || {}, SH = PL.SHAPES;""")
declare PL, SH
if not SH:
    return
# ----- path helpers: shapes are written on a 100 x 100 square and stretched to the real width and height -----
NUM = regex("-?\\d*\\.?\\d+(?:e-?\\d+)?", "g")
# Resizing: most shapes just scale, but shapes with round corners, notches or tails must not look stretched. REST gives, for such a shape, the parts of the 100 x 100 square that MAY stretch (bands); everything else keeps its size and sits at its edge. 'fit' keeps the whole shape undistorted in the middle of the box. Ellipses, blobs and Pen paths always stretch freely.
REST = {}
def axisMap(bands, W, s):
    B = 0
    def _cbbp4g_1(b):
        B += b[1] - b[0]
    bands.forEach(_cbbp4g_1)
    k = Math.max(0, (W - ((100 - B) * s)) / B) if (B > 0) else s
    def _cbbp4g_2(v):
        pos = 0
        var cur = 0
        var i
        var b
        cfor i = 0; i < bands.length; i += 1:
            b = bands[i]
            if v <= b[0]:
                return pos + ((v - cur) * s)
            pos += (b[0] - cur) * s
            if v <= b[1]:
                return pos + ((v - b[0]) * k)
            pos += (b[1] - b[0]) * k
            cur = b[1]
        return pos + ((v - cur) * s)
    return _cbbp4g_2
def stretch(d, w, h, z):
    def _cbbp4g_3(n):
        return +n.toFixed(2)
    def _cbbp4g_4(v):
        return v * sx
    def _cbbp4g_5(v):
        return v * sy
    sx = w / 100
    sy = h / 100
    f = _cbbp4g_3
    mx = _cbbp4g_4
    my = _cbbp4g_5
    rx = sx
    ry = sy
    if z:
        var s = Math.min(w, h) / 100
        if z == "fit":
            var ox = (w - (100 * s)) / 2
            var oy = (h - (100 * s)) / 2
            def _cbbp4g_6(v):
                return ox + (v * s)
            mx = _cbbp4g_6
            def _cbbp4g_7(v):
                return oy + (v * s)
            my = _cbbp4g_7
        else:
            mx = axisMap(z[0] or [], w, s)
            my = axisMap(z[1] or [], h, s)
        rx = ry = s
    def _cbbp4g_8(m, c, rest):
        n = (rest.match(NUM) or []).map(parseFloat)
        o = []
        var i
        if c == "Z":
            return "Z"
        if c == "H":
            cfor i = 0; i < n.length; i += 1:
                o.push(f(mx(n[i])))
            return "H" + o.join(" ")
        if c == "V":
            cfor i = 0; i < n.length; i += 1:
                o.push(f(my(n[i])))
            return "V" + o.join(" ")
        if c == "A":
            cfor i = 0; (i + 6) < (n.length + 0); i += 7:
                o.push(f(n[i] * rx), f(n[i + 1] * ry), n[i + 2], n[i + 3], n[i + 4], f(mx(n[i + 5])), f(my(n[i + 6])))
            return "A" + o.join(" ")
        cfor i = 0; (i + 1) < (n.length + 0); i += 2:
            o.push(f(mx(n[i])), f(my(n[i + 1])))
        return c + o.join(" ")
    return d.replace(regex("([MLHVCSQTAZ])([^MLHVCSQTAZ]*)", "g"), _cbbp4g_8)
def _cbbp4g_9(pts):
    def _cbbp4g_10(p):
        return (p[0] + " ") + p[1]
    return ("M" + pts.map(_cbbp4g_10).join("L")) + "Z"
poly = _cbbp4g_9
def _cbbp4g_11(pts):
    # moves and stretches points so they exactly fill the 100 x 100 box
    x0 = 1e9
    y0 = 1e9
    x1 = -1e9
    y1 = -1e9
    def _cbbp4g_12(p):
        x0 = Math.min(x0, p[0])
        x1 = Math.max(x1, p[0])
        y0 = Math.min(y0, p[1])
        y1 = Math.max(y1, p[1])
    pts.forEach(_cbbp4g_12)
    def _cbbp4g_13(p):
        return [((p[0] - x0) / ((x1 - x0) or 1)) * 100, ((p[1] - y0) / ((y1 - y0) or 1)) * 100]
    return pts.map(_cbbp4g_13)
fit = _cbbp4g_11
def _cbbp4g_14(pts):
    def _cbbp4g_15(p):
        return [+p[0].toFixed(2), +p[1].toFixed(2)]
    return pts.map(_cbbp4g_15)
round2 = _cbbp4g_14
def _cbbp4g_16(n, rot):
    pts = []
    cfor var i = 0; i < n; i += 1:
        var a = ((((-90) if (rot == None) else rot) * Math.PI) / 180) + (((i * 2) * Math.PI) / n)
        pts.push([50 + (50 * Math.cos(a)), 50 + (50 * Math.sin(a))])
    return poly(round2(fit(pts)))
ngon = _cbbp4g_16
def _cbbp4g_17(n, inner, rot):
    pts = []
    cfor var i = 0; i < (n * 2); i += 1:
        var r = inner if (i % 2) else 1
        var a = ((((-90) if (rot == None) else rot) * Math.PI) / 180) + ((i * Math.PI) / n)
        pts.push([50 + ((50 * r) * Math.cos(a)), 50 + ((50 * r) * Math.sin(a))])
    return poly(round2(fit(pts)))
star = _cbbp4g_17
def _cbbp4g_18(cx, cy, r):
    return ((((((((((((((((((("M" + (cx - r)) + " ") + cy) + "A") + r) + " ") + r) + " 0 1 1 ") + (cx + r)) + " ") + cy) + "A") + r) + " ") + r) + " 0 1 1 ") + (cx - r)) + " ") + cy) + "Z"
circ = _cbbp4g_18
# all circles turn the same way, so overlapping ones join instead of cancelling
def _cbbp4g_19(x, y, w, h):
    return ((((((((("M" + x) + " ") + y) + "H") + (x + w)) + "V") + (y + h)) + "H") + x) + "Z"
rect = _cbbp4g_19
def _cbbp4g_20(r, a):
    t = (a * Math.PI) / 180
    return [50 + (r * Math.cos(t)), 50 + (r * Math.sin(t))]
polar = _cbbp4g_20
def _cbbp4g_21(n, r, bump):
    d = ""
    p0 = polar(r, -90)
    d = (("M" + p0[0].toFixed(2)) + " ") + p0[1].toFixed(2)
    cfor var i = 1; i <= n; i += 1:
        var p = polar(r, (-90) + ((i * 360) / n))
        d += (((((("A" + bump) + " ") + bump) + " 0 0 1 ") + p[0].toFixed(2)) + " ") + p[1].toFixed(2)
    return d + "Z"
scallops = _cbbp4g_21
def _cbbp4g_22(n, rin, rout, hole):
    pts = []
    step = 360 / n
    var i
    cfor i = 0; i < n; i += 1:
        var c = (-90) + (i * step)
        def _cbbp4g_23(q):
            pts.push(polar(q[0], q[1]))
        [[rin, c - (step * 0.28)], [rout, c - (step * 0.16)], [rout, c + (step * 0.16)], [rin, c + (step * 0.28)]].forEach(_cbbp4g_23)
    return poly(round2(pts)) + circ(50, 50, hole)
gear = _cbbp4g_22
def _cbbp4g_24():
    d = circ(50, 50, 22)
    var i
    cfor i = 0; i < 12; i += 1:
        var a = i * 30
        d += poly(round2([polar(32, a - 7), polar(50, a), polar(32, a + 7)]))
    return d
sun = _cbbp4g_24
def _cbbp4g_25(n):
    d = circ(50, 50, 24)
    var i
    cfor i = 0; i < n; i += 1:
        var p = polar(31, (-90) + ((i * 360) / n))
        d += circ(+p[0].toFixed(2), +p[1].toFixed(2), 19)
    return d
flower = _cbbp4g_25
# ----- the shapes: [key, name, path on a 100 x 100 square (or a function of w and h), evenodd?] in categories -----
def _cbbp4g_26(w, h):
    r = Math.min(w, h) / 2
    return ((((((((((((((((((("M" + r) + " 0H") + (w - r)) + "A") + r) + " ") + r) + " 0 0 1 ") + (w - r)) + " ") + h) + "H") + r) + "A") + r) + " ") + r) + " 0 0 1 ") + r) + " 0Z"
def _cbbp4g_27(w, h):
    r = Math.min(w, h) / 2
    return ((((((((((((((((((("M" + r) + " 0H") + (w - r)) + "A") + r) + " ") + r) + " 0 0 1 ") + (w - r)) + " ") + h) + "H") + r) + "A") + r) + " ") + r) + " 0 0 1 ") + r) + " 0Z"
CATS = [["Basic", [["rect"], ["round"], ["squircle"], ["circle"], ["tri"], ["diamond"], ["pent"], ["hex"], ["sk-rtri", "Right triangle", "M0 0V100H100Z"], ["sk-hept", "Heptagon", ngon(7)], ["sk-oct", "Octagon", ngon(8, -67.5)], ["sk-dec", "Decagon", ngon(10)], ["sk-dodec", "Dodecagon", ngon(12, -75)], ["sk-trap", "Trapezoid", "M20 0H80L100 100H0Z"], ["sk-para", "Parallelogram", "M25 0H100L75 100H0Z"], ["sk-pill", "Pill", _cbbp4g_26], ["sk-semi", "Half circle", "M0 100A50 100 0 0 1 100 100Z"], ["sk-quarter", "Quarter circle", "M0 100V0A100 100 0 0 1 100 100Z"], ["sk-pie", "Pie", "M50 50H100A50 50 0 1 1 50 0Z"], ["sk-chord", "Chord", "M93.3 75A50 50 0 1 1 93.3 25Z"], ["sk-crescent", "Crescent", "M70 6.4A48 48 0 1 0 70 93.6A38 38 0 0 1 70 6.4Z"], ["sk-teardrop", "Teardrop", "M50 0C50 0 100 40 100 62A50 50 0 0 1 0 62C0 40 50 0 50 0Z"], ["ring"], ["sk-frame", "Frame", "M0 0H100V100H0ZM14 14V86H86V14Z", True], ["sk-lshape", "L shape", "M0 0H40V60H100V100H0Z"], ["sk-arch", "Arch", "M0 100V50A50 50 0 0 1 100 50V100Z"], ["sk-tab", "Tab", "M0 100V22Q0 0 22 0H78Q100 0 100 22V100Z"], ["sk-ticket", "Ticket", "M0 0H100V38A12 12 0 0 0 100 62V100H0V62A12 12 0 0 0 0 38Z"], ["sk-halfring", "Half ring", "M0 100A50 100 0 0 1 100 100H80A30 70 0 0 0 20 100Z"]]], ["Arrows", [["arrow"], ["sk-larrow", "Left arrow", poly([[100, 33], [40, 33], [40, 0], [0, 50], [40, 100], [40, 67], [100, 67]])], ["sk-uarrow", "Up arrow", poly([[33, 100], [33, 40], [0, 40], [50, 0], [100, 40], [67, 40], [67, 100]])], ["sk-darrow", "Down arrow", poly([[33, 0], [67, 0], [67, 60], [100, 60], [50, 100], [0, 60], [33, 60]])], ["sk-lrarrow", "Left right arrow", poly([[0, 50], [28, 12], [28, 34], [72, 34], [72, 12], [100, 50], [72, 88], [72, 66], [28, 66], [28, 88]])], ["sk-udarrow", "Up down arrow", poly([[50, 0], [88, 28], [66, 28], [66, 72], [88, 72], [50, 100], [12, 72], [34, 72], [34, 28], [12, 28]])], ["sk-quadarrow", "Four way arrow", poly([[50, 0], [72, 22], [58, 22], [58, 42], [78, 42], [78, 28], [100, 50], [78, 72], [78, 58], [58, 58], [58, 78], [72, 78], [50, 100], [28, 78], [42, 78], [42, 58], [22, 58], [22, 72], [0, 50], [22, 28], [22, 42], [42, 42], [42, 22], [28, 22]])], ["sk-chevron", "Chevron", poly([[0, 0], [60, 0], [100, 50], [60, 100], [0, 100], [40, 50]])], ["sk-chevron2", "Double chevron", poly([[0, 0], [30, 0], [65, 50], [30, 100], [0, 100], [35, 50]]) + poly([[35, 0], [65, 0], [100, 50], [65, 100], [35, 100], [70, 50]])], ["sk-pentarrow", "Pentagon arrow", poly([[0, 0], [70, 0], [100, 50], [70, 100], [0, 100]])], ["sk-notcharrow", "Notched arrow", poly([[0, 0], [70, 0], [100, 50], [70, 100], [0, 100], [30, 50]])], ["sk-stripearrow", "Striped arrow", (rect(0, 34, 12, 32) + rect(18, 34, 12, 32)) + poly([[36, 34], [64, 34], [64, 6], [100, 50], [64, 94], [64, 66], [36, 66]])], ["sk-bentarrow", "Bent arrow", poly([[0, 100], [0, 50], [10, 30], [30, 18], [56, 18], [56, 0], [100, 30], [56, 60], [56, 42], [38, 42], [28, 54], [28, 100]])], ["sk-uturn", "U-turn arrow", "M0 100V40A40 40 0 0 1 40 0H50A40 40 0 0 1 90 40V50H100L75 85L50 50H60V40A10 10 0 0 0 50 30H40A10 10 0 0 0 30 40V100Z"], ["sk-curvearrow", "Curved arrow", "M0 100A50 50 0 0 1 90 70L98.8 63.4L98.4 96.2L66.8 87.4L75.6 80.8A32 32 0 0 0 18 100Z"], ["sk-play", "Play", poly([[0, 0], [100, 50], [0, 100]])], ["sk-cornerarrow", "Corner arrow", poly([[0, 100], [0, 36], [60, 36], [60, 12], [100, 50], [60, 88], [60, 64], [26, 64], [26, 100]])]]], ["Stars", [["star"], ["sk-star4", "4 point star", star(4, 0.4)], ["sk-star6", "6 point star", star(6, 0.58)], ["sk-star7", "7 point star", star(7, 0.5)], ["sk-star8", "8 point star", star(8, 0.62)], ["sk-star10", "10 point star", star(10, 0.7)], ["burst"], ["sk-seal16", "Seal", star(16, 0.86)], ["sk-seal24", "Big seal", star(24, 0.92)], ["sk-sparkle", "Sparkle", "M50 0C54 30 70 46 100 50C70 54 54 70 50 100C46 70 30 54 0 50C30 46 46 30 50 0Z"], ["sk-badge", "Scalloped badge", scallops(14, 46, 12)], ["sk-flower", "Flower", flower(8)], ["sk-flower6", "Daisy", flower(6)], ["sk-gear", "Gear", gear(8, 38, 50, 14), True], ["sk-cog", "Cog", gear(12, 40, 50, 18), True]]], ["Callouts", [["bubble"], ["sk-speechoval", "Oval speech", "M50 4C26 4 6 20 6 42C6 60 18 74 36 80L22 98L54 82C78 80 94 64 94 42C94 20 74 4 50 4Z"], ["sk-speechl", "Speech, left tail", "M12 0H88A12 12 0 0 1 100 12V58A12 12 0 0 1 88 70H44L22 94V70H12A12 12 0 0 1 0 58V12A12 12 0 0 1 12 0Z"], ["sk-speechr", "Speech, right tail", "M12 0H88A12 12 0 0 1 100 12V58A12 12 0 0 1 88 70H78V94L56 70H12A12 12 0 0 1 0 58V12A12 12 0 0 1 12 0Z"], ["sk-speechsq", "Square callout", "M0 0H100V70H60L50 100L40 70H0Z"], ["sk-thought", "Thought", ("M26 72C10 72 4 60 6 50C8 40 16 34 24 34C24 18 38 8 52 12C60 4 76 6 80 20C92 20 98 32 96 44C94 60 84 72 72 72Z" + circ(30, 84, 7)) + circ(16, 95, 4.5)], ["sk-tag", "Tag", "M0 0H58L100 50L58 100H0ZM6 50A8 8 0 1 0 22 50A8 8 0 1 0 6 50Z", True], ["sk-banner", "Ribbon banner", "M0 20H24V84H0L10 52ZM76 20H100L90 52L100 84H76ZM14 0H86V66H14Z"], ["sk-note", "Folded note", "M0 0H100V70L70 100H0ZM70 100V70H100Z", True]]], ["Symbols", [["heart"], ["sk-check", "Check mark", "M4 54L18 40L38 60L82 12L96 26L38 88Z"], ["sk-xmark", "X mark", "M18 4L50 36L82 4L96 18L64 50L96 82L82 96L50 64L18 96L4 82L36 50L4 18Z"], ["sk-bolt", "Lightning", "M60 0L12 56H44L34 100L88 40H56Z"], ["sk-sun", "Sun", sun()], ["cloud"], ["drop"], ["sk-flag", "Flag", "M10 0H18V100H10ZM20 6H92L72 30L92 54H20Z"], ["sk-bookmark", "Bookmark", "M20 0H80V100L50 72L20 100Z"], ["sk-shield", "Shield", "M50 0L92 14V50C92 76 74 92 50 100C26 92 8 76 8 50V14Z"], ["sk-pin", "Map pin", "M50 100C50 100 12 62 12 38A38 38 0 1 1 88 38C88 62 50 100 50 100ZM36 38A14 14 0 1 0 64 38A14 14 0 1 0 36 38Z", True], ["sk-home", "House", "M50 0L100 44H86V100H58V66H42V100H14V44H0Z"], ["sk-leaf", "Leaf", "M8 92C8 40 40 8 92 8C92 60 60 92 8 92Z"], ["sk-eye", "Eye", "M0 50C20 14 80 14 100 50C80 86 20 86 0 50ZM36 50A14 14 0 1 0 64 50A14 14 0 1 0 36 50Z", True], ["sk-lock", "Padlock", rect(10, 42, 80, 58) + "M26 42V28A24 24 0 0 1 74 28V42H62V28A12 12 0 0 0 38 28V42Z"], ["sk-bell", "Bell", "M50 0C26 0 18 20 18 44C18 64 8 74 0 82H100C92 74 82 64 82 44C82 20 74 0 50 0ZM38 88A12 12 0 0 0 62 88Z"], ["sk-moon", "Moon", "M70 4A48 48 0 1 0 96 70A38 38 0 0 1 70 4Z"], ["sk-ribbon", "Award ribbon", circ(50, 36, 34) + "M26 62L14 100L50 86L86 100L74 62A34 34 0 0 1 26 62Z"]]], ["Flowchart", [["sk-fc-terminator", "Terminator", _cbbp4g_27], ["sk-fc-data", "Data", "M25 0H100L75 100H0Z"], ["sk-fc-document", "Document", "M0 0H100V82C84 72 70 90 50 82C30 74 16 92 0 82Z"], ["sk-fc-predef", "Predefined process", "M0 0H100V100H0ZM12 0H16V100H12ZM84 0H88V100H84Z", True], ["sk-fc-manual", "Manual input", "M0 22L100 0V100H0Z"], ["sk-fc-prep", "Preparation", poly([[0, 50], [20, 0], [80, 0], [100, 50], [80, 100], [20, 100]])], ["sk-fc-delay", "Delay", "M0 0H50A50 50 0 0 1 50 100H0Z"], ["sk-fc-db", "Database", "M0 15C0 4 22 0 50 0S100 4 100 15V85C100 96 78 100 50 100S0 96 0 85ZM0 15C0 27 22 31 50 31S100 27 100 15C100 24 78 25 50 25S0 24 0 15Z", True], ["sk-fc-display", "Display", "M0 50L18 0H80A20 50 0 0 1 80 100H18Z"], ["sk-fc-offpage", "Off page link", poly([[0, 0], [100, 0], [100, 60], [50, 100], [0, 60]])], ["sk-fc-merge", "Merge", poly([[0, 0], [100, 0], [50, 100]])], ["sk-fc-extract", "Extract", poly([[50, 0], [100, 100], [0, 100]])], ["sk-fc-or", "Or", (circ(50, 50, 50) + circ(50, 50, 42)) + poly([[47, 10], [53, 10], [53, 47], [90, 47], [90, 53], [53, 53], [53, 90], [47, 90], [47, 53], [10, 53], [10, 47], [47, 47]]), True], ["sk-fc-collate", "Collate", "M0 0H100L0 100H100Z"], ["sk-fc-sort", "Sort", "M50 0L100 50L50 100L0 50ZM0 48H100V52H0Z", True], ["sk-fc-internal", "Internal storage", (rect(0, 0, 100, 100) + rect(6, 6, 88, 88)) + poly([[20, 6], [26, 6], [26, 20], [94, 20], [94, 26], [20, 26]]), True]]], ["Frames", [["sk-plaque", "Plaque", "M14 0H86A14 14 0 0 0 100 14V86A14 14 0 0 0 86 100H14A14 14 0 0 0 0 86V14A14 14 0 0 0 14 0Z"], ["sk-snip", "Snipped corners", poly([[14, 0], [86, 0], [100, 14], [100, 86], [86, 100], [14, 100], [0, 86], [0, 14]])], ["sk-snip1", "One snipped corner", poly([[0, 0], [76, 0], [100, 24], [100, 100], [0, 100]])], ["sk-round1", "One round corner", "M0 0H76A24 24 0 0 1 100 24V100H0Z"], ["sk-fold", "Folded corner", "M0 0H100V70L70 100H0ZM70 100V70H100Z", True], ["sk-wavebanner", "Wavy banner", "M0 14C25 -6 25 34 50 14S75 -6 100 14V86C75 106 75 66 50 86S25 106 0 86Z"], ["sk-frame2", "Thin frame", "M0 0H100V100H0ZM7 7V93H93V7Z", True], ["sk-roundframe", "Round frame", circ(50, 50, 50) + circ(50, 50, 38), True], ["sk-bracket", "Bracket", "M40 0H0V100H40V90H10V10H40Z"], ["sk-brace", "Brace", "M50 0C30 0 36 40 36 40C36 46 30 50 20 50C30 50 36 54 36 60C36 60 30 100 50 100V92C40 92 44 60 44 60C44 52 34 50 34 50C34 50 44 48 44 40C44 40 40 8 50 8Z"]]], ["Math", [["cross"], ["sk-minus", "Minus", "M0 36H100V64H0Z"], ["sk-times", "Times", "M18 4L50 36L82 4L96 18L64 50L96 82L82 96L50 64L18 96L4 82L36 50L4 18Z"], ["sk-equals", "Equals", "M0 20H100V42H0ZM0 58H100V80H0Z"], ["sk-divide", "Divide", ("M0 42H100V58H0Z" + circ(50, 16, 11)) + circ(50, 84, 11)], ["sk-notequal", "Not equal", "M0 20H100V42H0ZM0 58H100V80H0ZM64 0L82 8L36 100L18 92Z"], ["sk-percent", "Percent", (circ(24, 24, 20) + circ(76, 76, 20)) + "M78 0L96 8L22 100L4 92Z"]]], ["Decor", [["blob"], ["sk-wave", "Wave", "M0 40C15 15 35 15 50 40S85 65 100 40V70C85 95 65 95 50 70S15 45 0 70Z"], ["sk-zigzag", "Zigzag", "M0 70L17 30L33 70L50 30L67 70L83 30L100 70V92L83 52L67 92L50 52L33 92L17 52L0 92Z"], ["sk-blob2", "Soft blob", "M20 10C50 -6 92 6 96 40C100 74 74 100 44 94C14 90 -4 60 4 34C8 22 12 14 20 10Z"], ["sk-blob3", "Pebble", "M30 8C60 0 100 20 94 56C88 90 50 104 22 86C-2 70 -4 22 30 8Z"], ["sk-droplet2", "Splash", "M50 0C62 20 62 28 82 22C74 42 80 46 100 54C80 62 78 70 86 90C66 84 58 88 50 100C42 88 34 84 14 90C22 70 20 62 0 54C20 46 26 42 18 22C38 28 38 20 50 0Z"], ["sk-sparkle2", "Twinkle", "M50 0L58 42L100 50L58 58L50 100L42 58L0 50L42 42Z"], ["sk-cloud2", "Puffy cloud", ((circ(30, 62, 24) + circ(52, 40, 28)) + circ(74, 62, 24)) + rect(30, 62, 44, 24)], ["sk-wedge", "Wedge", "M0 100L100 0V100Z"], ["sk-hill", "Hills", "M0 100V70C20 30 40 30 55 62C68 40 86 40 100 66V100Z"]]]]
REST["sk-plaque"] = [[[14, 86]], [[14, 86]]]
REST["sk-snip"] = REST["sk-plaque"]
REST["sk-snip1"] = [[[0, 76]], [[24, 100]]]
REST["sk-round1"] = REST["sk-snip1"]
REST["sk-ticket"] = [[[12, 88]], [[0, 38], [62, 100]]]
REST["sk-tab"] = [[[22, 78]], [[22, 100]]]
REST["sk-frame"] = [[[14, 86]], [[14, 86]]]
REST["sk-frame2"] = [[[7, 93]], [[7, 93]]]
REST["sk-speechl"] = [[[44, 88]], [[12, 58]]]
REST["sk-speechr"] = [[[12, 56]], [[12, 58]]]
REST["sk-speechsq"] = [[[0, 40], [60, 100]], [[0, 70]]]
REST["sk-note"] = [[[0, 70]], [[0, 70]]]
REST["sk-fold"] = REST["sk-note"]
REST["sk-fc-db"] = [[[0, 100]], [[31, 69]]]
REST["sk-bracket"] = [[[10, 40]], [[10, 90]]]
REST["sk-minus"] = [[[0, 100]], [[0, 36], [64, 100]]]
REST["sk-equals"] = [[[0, 100]], [[0, 20], [42, 58], [80, 100]]]
REST["sk-divide"] = [[[0, 39], [61, 100]], [[27, 42], [58, 73]]]
REST["sk-fc-predef"] = [[[16, 84]], [[0, 100]]]
REST["sk-fc-internal"] = [[[26, 94]], [[26, 94]]]
REST["sk-lshape"] = [[[40, 100]], [[0, 60]]]
def _cbbp4g_28(k):
    REST[k] = "fit"
["sk-gear", "sk-cog", "sk-sun", "sk-flower", "sk-flower6", "sk-badge", "sk-seal16", "sk-seal24", "sk-star4", "sk-star6", "sk-star7", "sk-star8", "sk-star10", "sk-ribbon", "sk-pin", "sk-bell", "sk-lock"].forEach(_cbbp4g_28)
# ----- register every new shape with Pally -----
FLAT = {}
ALL = []
# FLAT: shapes whose path depends on width and height (pills), shown wide in the box   // [category, key, name]
def _cbbp4g_29(c):
    def _cbbp4g_30(s):
        key = s[0]
        if (not SH[key]) and (s[2] != None):
            var spec = s[2]
            var eo = not (not s[3])
            if (typeof(spec)) == "function":
                FLAT[key] = 1
            def _cbbp4g_31(d, key):
                def _cbbp4g_32(w, h):
                    return stretch(d, w, h, REST[key])
                return _cbbp4g_32
            SH[key] = {"name": s[1], "evenodd": eo, "d": spec if ((typeof(spec)) == "function") else _cbbp4g_31(spec, key)}
        if SH[key]:
            ALL.push([c[0], key, SH[key].name or s[1]])
    c[1].forEach(_cbbp4g_30)
CATS.forEach(_cbbp4g_29)
def _cbbp4g_33(c):
    return c[0]
PL.shapeKit = {"categories": CATS.map(_cbbp4g_33), "all": ALL}
# ----- the box -----
box = None
cur = "All"
q = ""
css = document.createElement("style")
css.textContent = ((((((((".skit{position:fixed;z-index:160;width:min(620px,calc(100vw - 110px));height:min(600px,calc(100vh - 24px));display:flex;flex-direction:column;border-radius:var(--rm,16px);background:var(--panel,#10202b);color:var(--ink,#e8f1f7);border:1px solid var(--g9,#2a4152);box-shadow:0 24px 60px rgba(0,0,0,.55);font:500 13px Inter,system-ui,sans-serif;overflow:hidden;transform-origin:left center;animation:skin .16s ease-out}" + "@keyframes skin{from{opacity:0;transform:scale(.96)}to{opacity:1;transform:none}}") + ".skit-top{display:flex;align-items:center;gap:10px;padding:14px 16px 10px}.skit-top h4{margin:0;font:700 15px Inter,system-ui,sans-serif;flex:none}.skit-top input{flex:1;min-width:0;padding:8px 12px;border-radius:999px;border:1px solid var(--g9,#2a4152);background:var(--g2,rgba(255,255,255,.05));color:inherit;font:inherit;outline:none}.skit-top input:focus{border-color:var(--acc,#22d3ee)}") + ".skit-x{flex:none;width:30px;height:30px;border:0;border-radius:50%;background:transparent;color:inherit;cursor:pointer;font-size:18px;line-height:1}.skit-x:hover{background:rgba(128,128,128,.2)}") + ".skit-main{flex:1;display:flex;min-height:0;border-top:1px solid var(--g9,#2a4152)}.skit-cats{flex:none;width:132px;padding:10px 8px;overflow-y:auto;border-right:1px solid var(--g9,#2a4152);display:flex;flex-direction:column;gap:2px}") + ".skit-cats button{display:flex;justify-content:space-between;align-items:center;padding:8px 10px;border:0;border-radius:10px;background:transparent;color:var(--dim,#9db4c4);font:inherit;cursor:pointer;text-align:left}.skit-cats button small{opacity:.7;font-size:11px}.skit-cats button:hover{background:rgba(128,128,128,.14)}.skit-cats button.on{background:var(--acc,#22d3ee);color:#04161c;font-weight:700}") + ".skit-grid{flex:1;overflow-y:auto;padding:6px 14px 14px}.skit-grid h5{margin:14px 0 8px;font:700 11px Inter,system-ui,sans-serif;letter-spacing:.08em;text-transform:uppercase;color:var(--dim,#9db4c4)}.skit-tiles{display:grid;grid-template-columns:repeat(auto-fill,minmax(66px,1fr));gap:8px}") + ".skit-tile{display:flex;flex-direction:column;align-items:center;gap:5px;padding:8px 4px 6px;border:1px solid transparent;border-radius:12px;background:var(--g2,rgba(255,255,255,.05));color:inherit;font:inherit;font-size:10.5px;cursor:pointer;transition:transform .15s,border-color .15s,background .15s}.skit-tile:hover{transform:translateY(-2px);border-color:var(--acc,#22d3ee);background:rgba(34,211,238,.1)}") + ".skit-tile svg{width:38px;height:38px;color:var(--acc,#22d3ee);fill:currentColor;overflow:visible}.skit-tile span{max-width:100%;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;color:var(--dim,#9db4c4)}") + ".skit-foot{padding:9px 16px;border-top:1px solid var(--g9,#2a4152);color:var(--dim,#9db4c4);font-size:12px}.skit-none{padding:30px 10px;text-align:center;color:var(--dim,#9db4c4)}"
document.head.appendChild(css)
def close():
    if not box:
        return
    b = box
    box = None
    b.style.opacity = "0"
    b.style.transition = "opacity .12s"
    def _cbbp4g_34():
        b.remove()
    setTimeout(_cbbp4g_34, 130)
    document.removeEventListener("pointerdown", outside, True)
    document.removeEventListener("keydown", onKey, True)
def outside(e):
    if (box and (not box.contains(e.target))) and (not (e.target.closest and e.target.closest("#rail"))):
        close()
def onKey(e):
    if e.key == "Escape":
        e.stopPropagation()
        close()
def tile(k, name):
    s = SH[k]
    b = document.createElement("button")
    b.type = "button"
    b.className = "skit-tile"
    b.title = name
    d = ""
    flat = not (not FLAT[k])
    # shapes that depend on width and height (pills) are shown wide
    try:
        d = s.d(100, 52 if flat else 100, undefined, {})
    except Exception as e:
        d = ""
    b.innerHTML = ((((((("<svg viewBox=\"-2 -2 104 104\" aria-hidden=\"true\"><path transform=\"" + ("translate(0 24)" if flat else "")) + "\" d=\"") + d) + "\" fill-rule=\"") + ("evenodd" if s.evenodd else "nonzero")) + "\"/></svg><span>") + name.replace(regex("[<&]", "g"), "")) + "</span>"
    def _cbbp4g_35(e):
        if window.Palette and Palette.addShape:
            Palette.addShape(k)
        if not e.shiftKey:
            close()
    b.addEventListener("click", _cbbp4g_35)
    return b
def fill(grid):
    grid.textContent = ""
    term = q.trim().toLowerCase()
    shown = 0
    def _cbbp4g_36(c):
        if (cur != "All") and (cur != c[0]):
            return
        def _cbbp4g_37(a):
            return (a[0] == c[0]) and (((not term) or (a[2].toLowerCase().indexOf(term) >= 0)) or (c[0].toLowerCase().indexOf(term) >= 0))
        list = ALL.filter(_cbbp4g_37)
        if not list.length:
            return
        shown += list.length
        h = document.createElement("h5")
        h.textContent = c[0]
        grid.appendChild(h)
        t = document.createElement("div")
        t.className = "skit-tiles"
        def _cbbp4g_38(a):
            t.appendChild(tile(a[1], a[2]))
        list.forEach(_cbbp4g_38)
        grid.appendChild(t)
    CATS.forEach(_cbbp4g_36)
    if not shown:
        var n = document.createElement("div")
        n.className = "skit-none"
        n.textContent = "No shape matches that!"
        grid.appendChild(n)
def open(anchor):
    close()
    cur = "All"
    q = ""
    box = document.createElement("div")
    box.className = "skit"
    box.setAttribute("role", "dialog")
    box.setAttribute("aria-label", "Shape Kit")
    box.innerHTML = "<div class=\"skit-top\"><h4>Shape Kit</h4><input type=\"text\" placeholder=\"Search shapes\" aria-label=\"Search shapes\"><button class=\"skit-x\" type=\"button\" title=\"Close\" aria-label=\"Close\">&times;</button></div><div class=\"skit-main\"><div class=\"skit-cats\"></div><div class=\"skit-grid\"></div></div><div class=\"skit-foot\">Click a shape to add it to your page. Hold Shift to keep this box open and add more!</div>"
    document.body.appendChild(box)
    cats = box.querySelector(".skit-cats")
    grid = box.querySelector(".skit-grid")
    inp = box.querySelector("input")
    def _cbbp4g_39():
        cats.textContent = ""
        def _cbbp4g_40(c):
            return c[0]
        def _cbbp4g_41(n):
            b = document.createElement("button")
            b.type = "button"
            b.className = "on" if (n == cur) else ""
            def _cbbp4g_42(a):
                return a[0] == n
            count = ALL.length if (n == "All") else ALL.filter(_cbbp4g_42).length
            b.innerHTML = ((("<span>" + n) + "</span><small>") + count) + "</small>"
            def _cbbp4g_43():
                cur = n
                drawCats()
                fill(grid)
                grid.scrollTop = 0
            b.addEventListener("click", _cbbp4g_43)
            cats.appendChild(b)
        ["All"].concat(CATS.map(_cbbp4g_40)).forEach(_cbbp4g_41)
    drawCats = _cbbp4g_39
    drawCats()
    fill(grid)
    def _cbbp4g_44():
        q = inp.value
        fill(grid)
    inp.addEventListener("input", _cbbp4g_44)
    box.querySelector(".skit-x").addEventListener("click", close)
    r = anchor.getBoundingClientRect() if (anchor and anchor.getBoundingClientRect) else {"right": 70, "top": 80}
    h = box.offsetHeight
    box.style.left = (r.right + 12) + "px"
    box.style.top = Math.max(12, Math.min((innerHeight - h) - 12, r.top - 40)) + "px"
    def _cbbp4g_45():
        document.addEventListener("pointerdown", outside, True)
        document.addEventListener("keydown", onKey, True)
        inp.focus()
    setTimeout(_cbbp4g_45, 0)
def _cbbp4g_46(a):
    close() if box else open(a)
window.PallyShapeKit = {"open": open, "close": close, "toggle": _cbbp4g_46}
