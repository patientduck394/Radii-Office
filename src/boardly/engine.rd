# radix: js
# Boardly engine (Unlicense / CC0): the geometry of a whiteboard. No page code here.
# An object: { id, t, c (color), s (size), ...}   t = pen | hl (highlighter) | line | arrow | rect | ellipse | text | sticky
# pen and hl have pts [[x,y],...]; line and arrow have x1 y1 x2 y2; rect, ellipse, text and sticky have x y w h (text and sticky also text).
def _cbf9ke_1(root):
    js("'use strict'")
    uid = lambda: ("o" + Date.now().toString(36).slice(-4)) + Math.random().toString(36).slice(2, 6)
    @arrow
    def _cbf9ke_2(px, py, ax, ay, bx, by):
        dx = bx - ax
        dy = by - ay
        l2 = (dx * dx) + (dy * dy)
        t = ((((px - ax) * dx) + ((py - ay) * dy)) / l2) if l2 else 0
        t = Math.max(0, Math.min(1, t))
        return Math.hypot(px - (ax + (t * dx)), py - (ay + (t * dy)))
    dist = _cbf9ke_2
    # Douglas-Peucker: keeps the shape of a line with far fewer points
    def simplify(pts, tol):
        if pts.length < 3:
            return pts.slice()
        tol = tol or 0.8
        keep = new Array(pts.length).fill(False)
        keep[0] = keep[pts.length - 1] = True
        stack = [[0, pts.length - 1]]
        while stack.length:
            const [a, b] = stack.pop()
            let mx = 0
            let mi = -1
            cfor let i = a + 1; i < b; i += 1:
                const d = dist(pts[i][0], pts[i][1], pts[a][0], pts[a][1], pts[b][0], pts[b][1])
                if d > mx:
                    mx = d
                    mi = i
            if (mx > tol) and (mi > 0):
                keep[mi] = True
                stack.push([a, mi], [mi, b])
        return pts.filter(lambda _, i: keep[i])
    # a smooth path through the points: quadratic curves with the points as control and the midpoints as ends
    def smooth(pts):
        if not pts.length:
            return ""
        if pts.length == 1:
            return ((("M" + pts[0][0]) + " ") + pts[0][1]) + "l0.01 0"
        if pts.length == 2:
            return (((((("M" + pts[0][0]) + " ") + pts[0][1]) + "L") + pts[1][0]) + " ") + pts[1][1]
        d = (("M" + pts[0][0]) + " ") + pts[0][1]
        cfor let i = 1; i < (pts.length - 1); i += 1:
            const mx = (pts[i][0] + pts[i + 1][0]) / 2
            const my = (pts[i][1] + pts[i + 1][1]) / 2
            d += (((((("Q" + pts[i][0]) + " ") + pts[i][1]) + " ") + mx) + " ") + my
        l = pts[pts.length - 1]
        return (((d + "L") + l[0]) + " ") + l[1]
    def bounds(o):
        if o.pts:
            const xs = o.pts.map(lambda p: p[0])
            const ys = o.pts.map(lambda p: p[1])
            const h = (o.s or 4) / 2
            return {"x0": Math.min(*xs) - h, "y0": Math.min(*ys) - h, "x1": Math.max(*xs) + h, "y1": Math.max(*ys) + h}
        if (o.t == "line") or (o.t == "arrow"):
            const h = (o.s or 4) / 2
            return {"x0": Math.min(o.x1, o.x2) - h, "y0": Math.min(o.y1, o.y2) - h, "x1": Math.max(o.x1, o.x2) + h, "y1": Math.max(o.y1, o.y2) + h}
        return {"x0": o.x, "y0": o.y, "x1": o.x + o.w, "y1": o.y + o.h}
    # does a point (with some slack) touch the object? used for selecting and erasing
    def hit(o, px, py, slack):
        slack = slack or 6
        if o.pts:
            const r = ((o.s or 4) / 2) + slack
            cfor let i = 0; i < (o.pts.length - 1); i += 1:
                if dist(px, py, o.pts[i][0], o.pts[i][1], o.pts[i + 1][0], o.pts[i + 1][1]) <= r:
                    return True
            return (o.pts.length == 1) and (Math.hypot(px - o.pts[0][0], py - o.pts[0][1]) <= r)
        if (o.t == "line") or (o.t == "arrow"):
            return dist(px, py, o.x1, o.y1, o.x2, o.y2) <= (((o.s or 4) / 2) + slack)
        if o.t == "ellipse":
            const cx = o.x + (o.w / 2)
            const cy = o.y + (o.h / 2)
            const rx = (o.w / 2) + slack
            const ry = (o.h / 2) + slack
            const v = (((px - cx) * (px - cx)) / (rx * rx)) + (((py - cy) * (py - cy)) / (ry * ry))
            const inner = Math.max(0, (o.w / 2) - slack)
            const inY = Math.max(0, (o.h / 2) - slack)
            const iv = ((((px - cx) * (px - cx)) / (inner * inner)) + (((py - cy) * (py - cy)) / (inY * inY))) if (inner and inY) else 2
            return (v <= 1) and (o.fill or (iv >= 1))
        inside = (((px >= (o.x - slack)) and (px <= ((o.x + o.w) + slack))) and (py >= (o.y - slack))) and (py <= ((o.y + o.h) + slack))
        if (o.t == "rect") and (not o.fill):
            return inside and (not ((((px > (o.x + slack)) and (px < ((o.x + o.w) - slack))) and (py > (o.y + slack))) and (py < ((o.y + o.h) - slack))))
        return inside
    def move(o, dx, dy):
        if o.pts:
            o.pts = o.pts.map(lambda p: [p[0] + dx, p[1] + dy])
        elif (o.t == "line") or (o.t == "arrow"):
            o.x1 += dx
            o.y1 += dy
            o.x2 += dx
            o.y2 += dy
        else:
            o.x += dx
            o.y += dy
        return o
    esc = lambda s: String(s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
    @arrow
    def _cbf9ke_3(text, maxChars):
        out = []
        @arrow
        def _cbf9ke_4(line):
            cur = ""
            @arrow
            def _cbf9ke_5(w):
                if (((cur + " ") + w).trim().length > maxChars) and cur:
                    out.push(cur)
                    cur = w
                else:
                    cur = ((cur + " ") + w).trim()
            line.split(regex("\\s+", "")).forEach(_cbf9ke_5)
            out.push(cur)
        String(text).split("\n").forEach(_cbf9ke_4)
        return out
    wrapText = _cbf9ke_3
    # the markup for one object (used on screen and for export)
    def markup(o, ink):
        c = (o.c or ink) or "#222"
        s = o.s or 4
        st = ((("stroke=\"" + c) + "\" stroke-width=\"") + s) + "\" stroke-linecap=\"round\" stroke-linejoin=\"round\" fill=\"none\""
        if o.t == "pen":
            return ((("<path d=\"" + smooth(o.pts)) + "\" ") + st) + "/>"
        if o.t == "hl":
            return ((((("<path d=\"" + smooth(o.pts)) + "\" stroke=\"") + c) + "\" stroke-width=\"") + (s * 4)) + "\" stroke-linecap=\"butt\" stroke-linejoin=\"round\" fill=\"none\" opacity=\"0.35\"/>"
        if (o.t == "line") or (o.t == "arrow"):
            let m = ((((((((("<line x1=\"" + o.x1) + "\" y1=\"") + o.y1) + "\" x2=\"") + o.x2) + "\" y2=\"") + o.y2) + "\" ") + st) + "/>"
            if o.t == "arrow":
                const a = Math.atan2(o.y2 - o.y1, o.x2 - o.x1)
                const L = 10 + (s * 2)
                m += ((((((((((((("<path d=\"M" + (o.x2 - (L * Math.cos(a - 0.45)))) + " ") + (o.y2 - (L * Math.sin(a - 0.45)))) + "L") + o.x2) + " ") + o.y2) + "L") + (o.x2 - (L * Math.cos(a + 0.45)))) + " ") + (o.y2 - (L * Math.sin(a + 0.45)))) + "\" ") + st) + "/>"
            return m
        if o.t == "rect":
            return ((((((((("<rect x=\"" + o.x) + "\" y=\"") + o.y) + "\" width=\"") + o.w) + "\" height=\"") + o.h) + "\" rx=\"4\" ") + st) + "/>"
        if o.t == "ellipse":
            return ((((((((("<ellipse cx=\"" + (o.x + (o.w / 2))) + "\" cy=\"") + (o.y + (o.h / 2))) + "\" rx=\"") + (o.w / 2)) + "\" ry=\"") + (o.h / 2)) + "\" ") + st) + "/>"
        if o.t == "sticky":
            const lines = wrapText(o.text, Math.max(6, Math.floor(o.w / 9)))
            return (((((((((("<rect x=\"" + o.x) + "\" y=\"") + o.y) + "\" width=\"") + o.w) + "\" height=\"") + o.h) + "\" fill=\"") + (o.c or "#ffe66d")) + "\" stroke=\"rgba(0,0,0,.25)\" stroke-width=\"1\"/>") + lines.map(lambda l, i: ((((("<text x=\"" + (o.x + 10)) + "\" y=\"") + ((o.y + 24) + (i * 19))) + "\" font-size=\"15\" fill=\"#222\" font-family=\"system-ui,sans-serif\">") + esc(l)) + "</text>").join("")
        if o.t == "text":
            const fs = Math.max(12, o.s * 4)
            return String(o.text).split("\n").map(lambda l, i: ((((((((("<text x=\"" + o.x) + "\" y=\"") + ((o.y + fs) + ((i * fs) * 1.25))) + "\" font-size=\"") + fs) + "\" fill=\"") + c) + "\" font-family=\"system-ui,sans-serif\">") + esc(l)) + "</text>").join("")
        return ""
    def toSVG(objs, bg, ink):
        if not objs.length:
            return "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 100 100\"></svg>"
        x0 = 1e9
        y0 = 1e9
        x1 = -1e9
        y1 = -1e9
        @arrow
        def _cbf9ke_6(o):
            b = bounds(o)
            x0 = Math.min(x0, b.x0)
            y0 = Math.min(y0, b.y0)
            x1 = Math.max(x1, b.x1)
            y1 = Math.max(y1, b.y1)
        objs.forEach(_cbf9ke_6)
        pad = 30
        return (((((((((("<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"" + (x0 - pad)) + " ") + (y0 - pad)) + " ") + ((x1 - x0) + (pad * 2))) + " ") + ((y1 - y0) + (pad * 2))) + "\">") + ((((((((((("<rect x=\"" + (x0 - pad)) + "\" y=\"") + (y0 - pad)) + "\" width=\"") + ((x1 - x0) + (pad * 2))) + "\" height=\"") + ((y1 - y0) + (pad * 2))) + "\" fill=\"") + bg) + "\"/>") if bg else "")) + objs.map(lambda o: markup(o, ink or "#222")).join("")) + "</svg>"
    root.BoardlyEngine = {"uid": uid, "dist": dist, "simplify": simplify, "smooth": smooth, "bounds": bounds, "hit": hit, "move": move, "markup": markup, "toSVG": toSVG, "wrapText": wrapText}
_cbf9ke_1(window if ((typeof(window)) != "undefined") else globalThis)
