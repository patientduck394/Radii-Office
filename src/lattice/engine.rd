# radix: js
# Lattice engine (Unlicense / CC0): the maths of diagrams. No page code here.
# A diagram is { nodes: [{id, kind, x, y, w, h, text, color}], edges: [{id, from, to, text, route, arrow}] }.
# kinds: box, round, diamond, ellipse, para (parallelogram), cylinder, note, text.
def fn_root_mw4x(root):
    use strict
    def uid(p):
        return (p or "n") + Date.now().toString(36).slice(-4) + Math.random().toString(36).slice(2, 5)
    SIZE = {"box": [140, 60], "round": [140, 60], "diamond": [150, 90], "ellipse": [140, 70], "para": [150, 60], "cylinder": [120, 80], "note": [150, 90], "text": [120, 34]}
    def node(o):
        k = o.kind if SIZE[o.kind] else "box"
        s = SIZE[k]
        return {"id": o.id or uid("n"), "kind": k, "x": o.x or 0, "y": o.y or 0, "w": o.w or s[0], "h": o.h or s[1], "text": "" if o.text == None else String(o.text), "color": o.color or ""}
    def edge(o):
        return {"id": o.id or uid("e"), "from": o.from, "to": o.to, "text": o.text or "", "route": o.route or "ortho", "arrow": o.arrow != False}
    def center(n):
        return {"x": n.x + n.w / 2, "y": n.y + n.h / 2}
    # where the line from the middle of a shape toward (tx, ty) leaves the shape's outline
    def edgePoint(n, tx, ty):
        c = center(n)
        dx = tx - c.x
        dy = ty - c.y
        if not dx and not dy:
            return {"x": c.x, "y": c.y}
        hw = n.w / 2
        hh = n.h / 2
        if n.kind == "ellipse" or n.kind == "cylinder":
            const k = 1 / Math.sqrt(dx * dx / (hw * hw) + dy * dy / (hh * hh))
            return {"x": c.x + dx * k, "y": c.y + dy * k}
        if n.kind == "diamond":
            const k = 1 / (Math.abs(dx) / hw + Math.abs(dy) / hh)
            return {"x": c.x + dx * k, "y": c.y + dy * k}
        const k = Math.min(hw / Math.abs(dx or 1e-9), hh / Math.abs(dy or 1e-9))
        return {"x": c.x + dx * k, "y": c.y + dy * k}
    # the four side midpoints, used for tidy right-angle lines
    def sides(n):
        return {"t": {"x": n.x + n.w / 2, "y": n.y}, "b": {"x": n.x + n.w / 2, "y": n.y + n.h}, "l": {"x": n.x, "y": n.y + n.h / 2}, "r": {"x": n.x + n.w, "y": n.y + n.h / 2}}
    def route(a, b, kind):
        ca = center(a)
        cb = center(b)
        if kind == "straight":
            const p = edgePoint(a, cb.x, cb.y)
            const q = edgePoint(b, ca.x, ca.y)
            return {"pts": [p, q], "d": "M" + p.x + " " + p.y + "L" + q.x + " " + q.y, "label": {"x": (p.x + q.x) / 2, "y": (p.y + q.y) / 2}}
        A = sides(a)
        B = sides(b)
        dx = cb.x - ca.x
        dy = cb.y - ca.y
        horizontal = Math.abs(dx) * (a.h + b.h) >= Math.abs(dy) * (a.w + b.w) * 0.6 and Math.abs(dx) > (a.w + b.w) / 2 - 10
        let p
        let q
        let pts
        if horizontal:
            p = A.r if dx > 0 else A.l
            q = B.l if dx > 0 else B.r
            mx = (p.x + q.x) / 2
            pts = [p, {"x": mx, "y": p.y}, {"x": mx, "y": q.y}, q]
        else:
            p = A.b if dy > 0 else A.t
            q = B.t if dy > 0 else B.b
            my = (p.y + q.y) / 2
            pts = [p, {"x": p.x, "y": my}, {"x": q.x, "y": my}, q]
        if kind == "curve":
            h = horizontal
            c1 = {"x": (p.x + q.x) / 2, "y": p.y} if h else {"x": p.x, "y": (p.y + q.y) / 2}
            c2 = {"x": (p.x + q.x) / 2, "y": q.y} if h else {"x": q.x, "y": (p.y + q.y) / 2}
            return {"pts": [p, q], "d": "M" + p.x + " " + p.y + "C" + c1.x + " " + c1.y + "," + c2.x + " " + c2.y + "," + q.x + " " + q.y, "label": {"x": (p.x + q.x) / 2, "y": (p.y + q.y) / 2}}
        # drop pointless middle points when the shapes line up
        def keep_pt(pt, i):
            return i == 0 or i == pts.length - 1 or not (Math.abs(pts[i - 1].x - pt.x) < 0.5 and Math.abs(pts[i - 1].y - pt.y) < 0.5)
        clean = pts.filter(keep_pt)
        mid = clean[Math.floor((clean.length - 1) / 2)]
        nxt = clean[Math.floor((clean.length - 1) / 2) + 1] or mid
        def map_pt(pt, i):
            return ("L" if i else "M") + pt.x + " " + pt.y
        return {"pts": clean, "d": clean.map(map_pt).join(""), "label": {"x": (mid.x + nxt.x) / 2, "y": (mid.y + nxt.y) / 2}}
    # arrow head at the end of a polyline: three points
    def arrowHead(pts, size):
        size = size or 10
        e = pts[pts.length - 1]
        s = pts[pts.length - 2] or e
        a = Math.atan2(e.y - s.y, e.x - s.x)
        return [e, {"x": e.x - size * Math.cos(a - 0.45), "y": e.y - size * Math.sin(a - 0.45)}, {"x": e.x - size * Math.cos(a + 0.45), "y": e.y - size * Math.sin(a + 0.45)}]
    # layered layout: each node sits one column (or row) after its furthest parent; cycles are cut at the first back edge
    def layout(d, dir):
        dir = dir or "down"
        def map_n(n):
            return n.id
        ids = d.nodes.map(map_n)
        level = {}
        kids = {}
        parents = {}
        def each_i(i):
            kids[i] = []
            parents[i] = []
        ids.forEach(each_i)
        def each_e(e):
            if kids[e.from] and kids[e.to] and e.from != e.to:
                kids[e.from].push(e.to)
                parents[e.to].push(e.from)
        d.edges.forEach(each_e)
        state = {}
        def dfs(i):
            state[i] = 1
            def each_k(k):
                if state[k] == 1:
                    def keep_x(x):
                        return x != k
                    kids[i] = kids[i].filter(keep_x)
                    def keep_x_2(x):
                        return x != i
                    parents[k] = parents[k].filter(keep_x_2)
                elif not state[k]:
                    dfs(k)
            kids[i].slice().forEach(each_k)
            state[i] = 2
        def keep_i(i):
            return not parents[i].length
        def each_i_2(i):
            if not state[i]:
                dfs(i)
        ids.filter(keep_i).concat(ids).forEach(each_i_2)
        def lv(i):
            if level[i] != None:
                return level[i]
            level[i] = 0
            level[i] = 1 + Math.max(*parents[i].map(lv)) if parents[i].length else 0
            return level[i]
        ids.forEach(lv)
        byLevel = {}
        def each_i_3(i):
            (byLevel[level[i]] := byLevel[level[i]] or []).push(i)
        ids.forEach(each_i_3)
        def map_n_2(n):
            return [n.id, n]
        nodes = Object.fromEntries(d.nodes.map(map_n_2))
        gapA = 70
        gapB = 40
        off = 0
        def map_l(l):
            def reduce_s(s, i):
                return s + (nodes[i].w if dir == "down" else nodes[i].h) + gapB
            return l.reduce(reduce_s, -gapB)
        maxW = Math.max(*Object.values(byLevel).map(map_l), 0)
        def compare_a(a, b):
            return a - b
        def each_L(L):
            row = byLevel[L]
            # keep children near their parents: order by the average position of the parents already placed
            def compare_a_2(a, b):
                def avg(i):
                    def reduce_s_2(s, p):
                        return s + (nodes[p].x if dir == "down" else nodes[p].y)
                    return parents[i].reduce(reduce_s_2, 0) / parents[i].length if parents[i].length else 0
                return avg(a) - avg(b)
            row.sort(compare_a_2)
            def reduce_s_3(s, i):
                return s + (nodes[i].w if dir == "down" else nodes[i].h) + gapB
            total = row.reduce(reduce_s_3, -gapB)
            pos = (maxW - total) / 2
            def map_i(i):
                return nodes[i].h if dir == "down" else nodes[i].w
            thick = Math.max(*row.map(map_i))
            def each_i_4(i):
                n = nodes[i]
                if dir == "down":
                    n.x = pos
                    n.y = off
                    pos += n.w + gapB
                else:
                    n.x = off
                    n.y = pos
                    pos += n.h + gapB
            row.forEach(each_i_4)
            off += thick + gapA
        Object.keys(byLevel).map(Number).sort(compare_a).forEach(each_L)
        return d
    # Text to diagram. One idea per line:
    #   Start -> Check mail -> Done          a chain
    #   Check mail -> Reply: yes             a label after the colon
    #   (Rounded) [Box] {Diamond?} ((Ellipse)) <Note>   shapes by brackets; a name without brackets is a box
    #   A -- B                               a line without an arrow
    def fromText(text):
        nodes = []
        edges = []
        byName = {}
        def shapeOf(s):
            s = s.trim()
            let m
            if (m := regex(r"^\(\((.*)\)\)$", "").exec(s)):
                return ["ellipse", m[1]]
            if (m := regex(r"^\((.*)\)$", "").exec(s)):
                return ["round", m[1]]
            if (m := regex(r"^\{(.*)\}$", "").exec(s)):
                return ["diamond", m[1]]
            if (m := regex(r"^\[\((.*)\)\]$", "").exec(s)):
                return ["cylinder", m[1]]
            if (m := regex(r"^\[(.*)\]$", "").exec(s)):
                return ["box", m[1]]
            if (m := regex(r"^<(.*)>$", "").exec(s)):
                return ["note", m[1]]
            if (m := regex(r"^\/(.*)\/$", "").exec(s)):
                return ["para", m[1]]
            return ["box", s]
        def get(raw):
            kind, name = shapeOf(raw)
            key = name.replace(regex(r"\?$", ""), "").trim().toLowerCase()
            if not key:
                return None
            if not byName[key]:
                byName[key] = node({"kind": "diamond" if regex(r"\?$", "").test(name) and kind == "box" else kind, "text": name.replace(regex(r"\?$", ""), "?").trim()})
                nodes.push(byName[key])
            elif kind != "box" and byName[key].kind == "box":
                byName[key].kind = kind
            return byName[key]
        def each_line(line):
            line = line.replace(regex(r"#.*$", ""), "").trim()
            if not line:
                return
            label = ""
            lm = regex(r"^(.*?)\s*:\s*([^:>\])}]*)$", "").exec(line)
            if lm and regex(r"-", "").test(lm[1]):
                line = lm[1]
                label = lm[2].trim()
            parts = line.split(regex(r"\s*(-->|->|--)\s*", ""))
            if parts.length == 1:
                get(parts[0])
                return
            cfor let i = 0; i + 2 < parts.length + 1 and i + 2 <= parts.length - 1 + 1; i += 2:
                a = get(parts[i])
                b = get(parts[i + 2])
                if a and b:
                    edges.push(edge({"from": a.id, "to": b.id, "text": label if i + 2 == parts.length - 1 else "", "arrow": parts[i + 1] != "--"}))
        String(text).split("\n").forEach(each_line)
        return layout({"nodes": nodes, "edges": edges}, "down")
    def shape(n, theme):
        o = ""
        fill = n.color or theme.fill
        st = "fill=\"" + fill + "\" stroke=\"" + theme.line + "\" stroke-width=\"2\""
        if n.kind == "ellipse":
            o += "<ellipse cx=\"" + (n.x + n.w / 2) + "\" cy=\"" + (n.y + n.h / 2) + "\" rx=\"" + n.w / 2 + "\" ry=\"" + n.h / 2 + "\" " + st + "/>"
        elif n.kind == "diamond":
            def reduce_s_4(s, v, i):
                return s + ("," if i % 2 else " ") + v
            o += "<polygon points=\"" + [n.x + n.w / 2, n.y, n.x + n.w, n.y + n.h / 2, n.x + n.w / 2, n.y + n.h, n.x, n.y + n.h / 2].reduce(reduce_s_4, "").trim() + "\" " + st + "/>"
        elif n.kind == "round":
            o += "<rect x=\"" + n.x + "\" y=\"" + n.y + "\" width=\"" + n.w + "\" height=\"" + n.h + "\" rx=\"" + n.h / 2 + "\" " + st + "/>"
        elif n.kind == "para":
            o += "<polygon points=\"" + (n.x + 20) + "," + n.y + " " + (n.x + n.w) + "," + n.y + " " + (n.x + n.w - 20) + "," + (n.y + n.h) + " " + n.x + "," + (n.y + n.h) + "\" " + st + "/>"
        elif n.kind == "cylinder":
            o += "<path d=\"M" + n.x + " " + (n.y + 12) + "a" + n.w / 2 + " 12 0 0 1 " + n.w + " 0v" + (n.h - 24) + "a" + n.w / 2 + " 12 0 0 1 -" + n.w + " 0z\" " + st + "/><path d=\"M" + n.x + " " + (n.y + 12) + "a" + n.w / 2 + " 12 0 0 0 " + n.w + " 0\" fill=\"none\" stroke=\"" + theme.line + "\" stroke-width=\"2\"/>"
        elif n.kind == "note":
            o += "<path d=\"M" + n.x + " " + n.y + "h" + (n.w - 18) + "l18 18v" + (n.h - 18) + "h-" + n.w + "z\" fill=\"" + (n.color or "#fff4a8") + "\" stroke=\"" + theme.line + "\" stroke-width=\"2\"/>"
        elif n.kind != "text":
            o += "<rect x=\"" + n.x + "\" y=\"" + n.y + "\" width=\"" + n.w + "\" height=\"" + n.h + "\" rx=\"6\" " + st + "/>"
        return o
    def toSVG(d, theme):
        theme = theme or {"ink": "#1a1a1a", "fill": "#ffffff", "line": "#444"}
        def map_n_3(n):
            return [n.id, n]
        idx = Object.fromEntries(d.nodes.map(map_n_3))
        x0 = 1e9
        y0 = 1e9
        x1 = -1e9
        y1 = -1e9
        def each_n(n):
            x0 = Math.min(x0, n.x)
            y0 = Math.min(y0, n.y)
            x1 = Math.max(x1, n.x + n.w)
            y1 = Math.max(y1, n.y + n.h)
        d.nodes.forEach(each_n)
        if not d.nodes.length:
            x0 = y0 = 0
            x1 = y1 = 100
        pad = 30
        def esc(s):
            def replace_c(c):
                return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
            return String(s).replace(regex(r'[&<>"]', "g"), replace_c)
        o = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"" + (x0 - pad) + " " + (y0 - pad) + " " + (x1 - x0 + pad * 2) + " " + (y1 - y0 + pad * 2) + "\" font-family=\"system-ui,sans-serif\" font-size=\"14\">"
        def each_e_2(e):
            a = idx[e.from]
            b = idx[e.to]
            if not a or not b:
                return
            r = route(a, b, e.route)
            o += "<path d=\"" + r.d + "\" fill=\"none\" stroke=\"" + theme.line + "\" stroke-width=\"2\"/>"
            if e.arrow:
                h = arrowHead(r.pts)
                def map_p(p):
                    return p.x + "," + p.y
                o += "<polygon points=\"" + h.map(map_p).join(" ") + "\" fill=\"" + theme.line + "\"/>"
            if e.text:
                o += "<text x=\"" + r.label.x + "\" y=\"" + (r.label.y - 5) + "\" text-anchor=\"middle\" fill=\"" + theme.ink + "\">" + esc(e.text) + "</text>"
        d.edges.forEach(each_e_2)
        def each_n_2(n):
            o += shape(n, theme)
            lines = String(n.text).split("\n")
            def each_t(t, i):
                o += "<text x=\"" + (n.x + n.w / 2) + "\" y=\"" + (n.y + n.h / 2 + (i - (lines.length - 1) / 2) * 17 + 5) + "\" text-anchor=\"middle\" fill=\"" + ("#222" if n.kind == "note" else theme.ink) + "\">" + esc(t) + "</text>"
            lines.forEach(each_t)
        d.nodes.forEach(each_n_2)
        return o + "</svg>"
    root.LatticeEngine = {"shape": shape, "SIZE": SIZE, "uid": uid, "node": node, "edge": edge, "center": center, "edgePoint": edgePoint, "route": route, "arrowHead": arrowHead, "layout": layout, "fromText": fromText, "toSVG": toSVG}
fn_root_mw4x(window if typeof(window) != "undefined" else globalThis)
